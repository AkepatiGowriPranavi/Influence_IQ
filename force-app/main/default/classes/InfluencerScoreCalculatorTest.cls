@IsTest
private class InfluencerScoreCalculatorTest {

    @IsTest
    static void testCalculateScore() {

        Decimal result =
            InfluencerScoreCalculator.calculateScore(50000, 5);

        System.assertEquals(
            Decimal.valueOf('50.00'),
            result
        );
    }

    @IsTest
    static void testMaximumScore() {

        Decimal result =
            InfluencerScoreCalculator.calculateScore(200000, 15);

        System.assertEquals(
            Decimal.valueOf('100.00'),
            result
        );
    }

    @IsTest
    static void testNullValues() {

        Decimal result =
            InfluencerScoreCalculator.calculateScore(null, null);

        System.assertEquals(
            Decimal.valueOf('0.00'),
            result
        );
    }
}