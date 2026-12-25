package examples.usersgql;

import examples.LocalApi;
import io.karatelabs.junit6.Karate;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;

class UsersGqlRunner {
    private static LocalApi api;

    @BeforeAll
    static void startMock() {
        api = LocalApi.start();
    }

    @Karate.Test
    Karate testUsers() {
        return Karate.run("users-gql").relativeTo(getClass())
                .systemProperty("starter.baseUrl", api.url())
                .outputJunitXml(true);
    }

    @AfterAll
    static void stopMock() {
        if (api != null) api.close();
    }
}
