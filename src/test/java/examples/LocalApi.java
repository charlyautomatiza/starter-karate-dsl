package examples;

import io.karatelabs.core.MockServer;

/** One ephemeral loopback-only test double per runner. No live services or credentials. */
public final class LocalApi implements AutoCloseable {
    private final MockServer server;

    private LocalApi(MockServer server) {
        this.server = server;
    }

    public static LocalApi start() {
        return new LocalApi(MockServer.feature("classpath:mocks/user-api.feature")
                .host("127.0.0.1")
                .port(0)
                .start());
    }

    public String url() {
        return "http://127.0.0.1:" + server.getPort();
    }

    @Override
    public void close() {
        server.stopAndWait();
    }
}
