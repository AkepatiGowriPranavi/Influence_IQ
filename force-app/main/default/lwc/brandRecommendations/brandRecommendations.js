import { LightningElement, api, wire } from 'lwc';
import getRecommendedInfluencers from '@salesforce/apex/BrandRecommendationController.getRecommendedInfluencers';

const COLUMNS = [
    { label: 'Match Rank', fieldName: 'rank', type: 'number', initialWidth: 120 },
    { label: 'Influencer Name', fieldName: 'Name', type: 'text' },
    { label: 'Category', fieldName: 'categoryDisplay', type: 'text' },
    { label: 'Score', fieldName: 'Influencer_Score__c', type: 'number', initialWidth: 110 }
];

export default class BrandRecommendations extends LightningElement {
    @api recordId;
    columns = COLUMNS;
    recommendations = [];
    error;

    @wire(getRecommendedInfluencers, { brandId: '$recordId' })
    wiredInfluencers({ error, data }) {
        if (data) {
            this.recommendations = data.map((row, index) => {
                const catKey = Object.keys(row).find((k) => k.toLowerCase().includes('categ'));
                return {
                    ...row,
                    rank: index + 1,
                    categoryDisplay: catKey ? row[catKey] : ''
                };
            });
            this.error = undefined;
        } else if (error) {
            this.error = error.body ? error.body.message : error.message;
            this.recommendations = [];
        }
    }
}