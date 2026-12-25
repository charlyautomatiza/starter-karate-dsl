import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;
import com.sun.net.httpserver.HttpsConfigurator;
import com.sun.net.httpserver.HttpsServer;
import org.apache.maven.wrapper.DistributionInstaller;

import javax.net.ssl.KeyManagerFactory;
import javax.net.ssl.SSLContext;
import java.io.IOException;
import java.net.InetSocketAddress;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.KeyStore;
import java.util.Base64;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicReference;

/** Loopback-only regression for both script wrappers' shared installer. */
public final class WrapperAuthTest {
    private static final String AUTH = "Basic " + Base64.getEncoder().encodeToString(
            "fixture:fixture-only".getBytes(StandardCharsets.UTF_8));

    private static void check(boolean value, String description) {
        if (!value) throw new AssertionError(description);
    }

    private static URI url(HttpServer server, String path) {
        return URI.create((server instanceof HttpsServer ? "https" : "http")
                + "://127.0.0.1:" + server.getAddress().getPort() + path);
    }

    private static void redirect(HttpExchange exchange, URI destination) throws IOException {
        exchange.getResponseHeaders().add("Location", destination.toString());
        exchange.sendResponseHeaders(302, -1);
        exchange.close();
    }

    private static void ok(HttpExchange exchange) throws IOException {
        byte[] bytes = "fixture".getBytes(StandardCharsets.UTF_8);
        exchange.sendResponseHeaders(200, bytes.length);
        try (var stream = exchange.getResponseBody()) { stream.write(bytes); }
    }

    private static void failure(URI source, Path file, String expected) throws IOException {
        try {
            DistributionInstaller.download(source, file, "wrapper-regression");
            throw new AssertionError("Expected rejection: " + source);
        } catch (IOException e) {
            check(e.getMessage().contains(expected), "Unexpected exception: " + e);
            check(!Files.exists(file), "Rejected download created output");
        }
    }

    public static void main(String[] args) throws Exception {
        Path dir = Path.of(args[0]);
        InetSocketAddress address = new InetSocketAddress("127.0.0.1", 0);
        HttpServer origin = HttpServer.create(address, 0);
        HttpServer other = HttpServer.create(address, 0);
        HttpsServer tls = HttpsServer.create(address, 0);
        KeyStore keys = KeyStore.getInstance("PKCS12");
        char[] password = "fixture-only".toCharArray();
        try (var in = Files.newInputStream(dir.resolve("test.p12"))) { keys.load(in, password); }
        KeyManagerFactory km = KeyManagerFactory.getInstance(KeyManagerFactory.getDefaultAlgorithm());
        km.init(keys, password);
        SSLContext context = SSLContext.getInstance("TLS");
        context.init(km.getKeyManagers(), null, null);
        tls.setHttpsConfigurator(new HttpsConfigurator(context));

        AtomicReference<String> sameHeader = new AtomicReference<>();
        AtomicInteger foreignRequests = new AtomicInteger();
        AtomicInteger foreignAuth = new AtomicInteger();
        AtomicInteger downgradeHits = new AtomicInteger();

        origin.createContext("/same", exchange -> redirect(exchange, url(origin, "/same-target")));
        origin.createContext("/same-target", exchange -> {
            sameHeader.set(exchange.getRequestHeaders().getFirst("Authorization"));
            ok(exchange);
        });
        origin.createContext("/cross-public", exchange -> redirect(exchange, url(other, "/public")));
        origin.createContext("/cross-challenge", exchange -> redirect(exchange, url(other, "/challenge")));
        other.createContext("/public", exchange -> {
            foreignRequests.incrementAndGet();
            if (exchange.getRequestHeaders().containsKey("Authorization")) foreignAuth.incrementAndGet();
            ok(exchange);
        });
        other.createContext("/challenge", exchange -> {
            foreignRequests.incrementAndGet();
            if (exchange.getRequestHeaders().containsKey("Authorization")) foreignAuth.incrementAndGet();
            exchange.getResponseHeaders().add("WWW-Authenticate", "Basic realm=\"separate-origin\"");
            exchange.sendResponseHeaders(401, -1);
            exchange.close();
        });
        other.createContext("/downgraded", exchange -> { downgradeHits.incrementAndGet(); ok(exchange); });
        tls.createContext("/downgrade", exchange -> redirect(exchange, url(other, "/downgraded")));
        origin.start(); other.start(); tls.start();
        try {
            Path same = dir.resolve("same");
            DistributionInstaller.download(url(origin, "/same"), same, "wrapper-regression");
            check(AUTH.equals(sameHeader.get()), "Same-origin auth was lost");
            check(Files.readString(same).equals("fixture"), "Same-origin body");

            Path cross = dir.resolve("cross");
            DistributionInstaller.download(url(origin, "/cross-public"), cross, "wrapper-regression");
            check(Files.readString(cross).equals("fixture"), "Cross-origin public download failed");
            failure(url(origin, "/cross-challenge"), dir.resolve("unauthorized"), "HTTP 401");
            check(foreignRequests.get() >= 2, "Cross-port requests never reached target");
            check(foreignAuth.get() == 0, "Credentials escaped to another port");

            failure(url(tls, "/downgrade"), dir.resolve("downgraded"), "Refused unsafe redirect");
            check(downgradeHits.get() == 0, "Cleartext target was contacted");
            System.out.println("PASS: same-origin auth, cross-port public redirect, cross-port challenge, HTTPS downgrade rejection");
        } finally {
            tls.stop(0); other.stop(0); origin.stop(0);
        }
    }
}
