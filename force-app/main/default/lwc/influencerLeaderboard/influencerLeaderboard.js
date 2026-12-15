import { LightningElement, wire } from 'lwc';
import { loadScript } from 'lightning/platformResourceLoader';
import ChartJS from '@salesforce/resourceUrl/ChartJS';
import getTopInfluencers from '@salesforce/apex/InfluencerLeaderBoardController.getTopInfluencers';

const COLUMNS = [
    { label: 'Rank', fieldName: 'rank', type: 'number', initialWidth: 75, cellAttributes: { alignment: 'left' } },
    { label: 'Influencer', fieldName: 'Name', type: 'text' },
    { label: 'category', fieldName: 'category__c', type: 'text' },
    { label: 'Score', fieldName: 'Influencer_Score__c', type: 'number', initialWidth: 90 }
];

export default class InfluencerLeaderboard extends LightningElement {
    columns = COLUMNS;
    leaderboardData = [];
    error;
    chart;
    chartJsInitialized = false;

    @wire(getTopInfluencers)
    wiredInfluencers({ error, data }) {
        if (data) {
            this.error = undefined;
            this.leaderboardData = data.map((item, index) => ({
                ...item,
                rank: index + 1
            }));
            this.updateChart();
        } else if (error) {
            this.error = error.body ? error.body.message : JSON.stringify(error);
            this.leaderboardData = [];
        }
    }

    renderedCallback() {
        if (this.chartJsInitialized) {
            return;
        }
        this.chartJsInitialized = true;

        loadScript(this, ChartJS)
            .then(() => {
                this.initializeChart();
            })
            .catch((err) => {
                this.error = 'Error loading ChartJS: ' + err.message;
            });
    }

    initializeChart() {
        const container = this.template.querySelector('.chart-container');
        if (!container) {
            return;
        }
        const canvas = document.createElement('canvas');
        container.appendChild(canvas);
        const ctx = canvas.getContext('2d');

        this.chart = new window.Chart(ctx, {
            type: 'bar',
            data: {
                labels: this.leaderboardData.map((item) => item.Name),
                datasets: [{
                    label: 'Influencer Score',
                    data: this.leaderboardData.map((item) => item.Influencer_Score__c),
                    backgroundColor: 'rgba(1, 118, 211, 0.7)',
                    borderColor: 'rgba(1, 118, 211, 1)',
                    borderWidth: 1
                }]
            },
            options: {
                responsive: true,
                scales: {
                    y: { beginAtZero: true }
                }
            }
        });
    }

    updateChart() {
        if (this.chart) {
            this.chart.data.labels = this.leaderboardData.map((item) => item.Name);
            this.chart.data.datasets[0].data = this.leaderboardData.map((item) => item.Influencer_Score__c);
            this.chart.update();
        }
    }
}