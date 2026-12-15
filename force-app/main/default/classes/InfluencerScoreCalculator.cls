public class InfluencerScoreCalculator {
 public static Decimal calculateScore(
        Decimal followers,
        Decimal engagementRate
    ) {
        if (followers == null || followers < 0) {
            followers = 0;
        }

        if (engagementRate == null || engagementRate < 0) {
            engagementRate = 0;
        }

        // Followers contribute a maximum of 40 points
        Decimal followerScore = (followers / 100000) * 40;

        if (followerScore > 40) {
            followerScore = 40;
        }

        // Engagement contributes a maximum of 60 points
        Decimal engagementScore = (engagementRate / 10) * 60;

        if (engagementScore > 60) {
            engagementScore = 60;
        }

        Decimal totalScore = followerScore + engagementScore;

        return totalScore.setScale(2);
    }
}