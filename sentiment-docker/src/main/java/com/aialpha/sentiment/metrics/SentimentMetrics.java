package com.aialpha.sentiment.metrics;

import io.micrometer.core.instrument.DistributionSummary;
import io.micrometer.core.instrument.Counter;
import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.Timer;
import org.springframework.stereotype.Component;

import java.time.Duration;
import java.util.concurrent.atomic.AtomicInteger;

@Component
public class SentimentMetrics {

    private final MeterRegistry meterRegistry;
    private final AtomicInteger companiesGauge;

    // Constructor injection of MeterRegistry
    public SentimentMetrics(MeterRegistry meterRegistry) {
        this.meterRegistry = meterRegistry;
        AtomicInteger gauge = meterRegistry.gauge(
                "sentiment.analysis.companies.gauge",
                new AtomicInteger(0));
        this.companiesGauge = (gauge != null) ? gauge : new AtomicInteger(0);
    }

    /**
     * Example implementation: Counter for sentiment analysis requests
     * This counter tracks the total number of sentiment analyses by sentiment type and company
     */
    public void recordAnalysis(String sentiment, String company) {
        Counter.builder("sentiment.analysis.total")
                .tag("sentiment", sentiment)
                .tag("company", company)
                .description("Total number of sentiment analysis requests")
                .register(meterRegistry)
                .increment();
    }

    public void recordDuration(long milliseconds, String company, String model) {
        Timer.builder("sentiment.analysis.duration")
                .tag("company", company)
                .tag("model", model)
                .description("Latency from request to Bedrock response")
                .register(meterRegistry)
                .record(Duration.ofMillis(milliseconds));
    }

    public void recordCompaniesDetected(int count) {
        companiesGauge.set(count);
    }

    public void recordConfidence(double confidence, String sentiment, String company) {
        DistributionSummary.builder("sentiment.analysis.confidence")
                .description("Confidence score per company result (0-1)")
                .baseUnit("ratio")
                .tag("sentiment", sentiment)
                .tag("company", company)
                .maximumExpectedValue(1.0)
                .minimumExpectedValue(0.0001)
                .publishPercentileHistogram()
                .register(meterRegistry)
                .record(confidence);
    }
}
