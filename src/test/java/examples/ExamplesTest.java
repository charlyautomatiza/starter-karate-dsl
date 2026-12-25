package examples;

import io.karatelabs.core.Runner;
import io.karatelabs.core.SuiteResult;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class ExamplesTest {
    @Test
    void testParallel() {
        try (LocalApi api = LocalApi.start()) {
            SuiteResult results = Runner.path("classpath:examples")
                    .systemProperty("starter.baseUrl", api.url())
                    .outputCucumberJson(true)
                    .outputJunitXml(true)
                    .parallel(5);
            assertTrue(results.getScenarioCount() > 0,
                    "No scenarios executed. Check your path or tag filter.");
            assertFalse(results.isFailed(), () -> String.join("\n", results.getErrors()));
            assertFalse(results.isCancelled(), () -> "Run cancelled: " + results.getCancelReason());
        }
    }
}
