import { LightningElement, wire } from 'lwc';
import { loadScript } from 'lightning/platformResourceLoader';
import ChartJS from '@salesforce/resourceUrl/ChartJS';
import getTopInfluencers from '@salesforce/apex/InfluencerLeaderBoardController.getTopInfluencers';

const COLUMNS = [
    { label: 'Rank', fieldName: 'rank', type: 'number', initialWidth: 80 },
    { label: 'Influencer Name', fieldName: 'Name', type: 'text' },
    { label: 'Category', fieldName: 'Category__c', type: 'text' },
    { label: 'Score', fieldName: 'Influencer_Score__c', type: 'number' }
];

export default class InfluencerChart extends LightningElement {
    influencers = [];
    columns = COLUMNS;
    chart;
    chartjsInitialized = false;

    @wire(getTopInfluencers)
    wiredInfluencers({ data, error }) {
        if (data) {
            this.influencers = data.map((row, index) => ({
                ...row,
                rank: index + 1
            }));
            this.renderChart();
        } else if (error) {
            console.error('Error loading influencers:', error);
        }
    }

    renderedCallback() {
        if (this.chartjsInitialized) return;
        this.chartjsInitialized = true;

        loadScript(this, ChartJS)
            .then(() => this.renderChart())
            .catch(err => console.error('ChartJS load error:', err));
    }

    renderChart() {
        const canvas = this.template.querySelector('canvas.scoreChart');
        if (!canvas || !window.Chart || !this.influencers.length) return;

        if (this.chart) this.chart.destroy();

        this.chart = new window.Chart(canvas.getContext('2d'), {
            type: 'bar',
            data: {
                labels: this.influencers.map(inf => `#${inf.rank} ${inf.Name}`),
                datasets: [{
                    label: 'Influencer Score',
                    data: this.influencers.map(inf => inf.Influencer_Score__c),
                    backgroundColor: '#0176d3'
                }]
            }
        });
    }
}