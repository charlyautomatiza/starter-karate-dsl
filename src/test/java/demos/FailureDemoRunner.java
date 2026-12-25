package demos;

import examples.LocalApi;
import io.karatelabs.core.Runner;
import io.karatelabs.core.SuiteResult;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertFalse;

class FailureDemoRunner {
    @Test
    void demonstrateFailureReport() {
        try (LocalApi api = LocalApi.start()) {
            SuiteResult results = Runner.path("classpath:demos/reporting-failure.feature")
                    .systemProperty("starter.baseUrl", api.url())
                    .outputJunitXml(true)
                    .outputDir("target/failure-demo-reports")
                    .parallel(1);
            assertFalse(results.isFailed(), () -> String.join("\n", results.getErrors()));
        }
    }
}
