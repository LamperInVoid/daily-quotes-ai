const categories = ['Motivation','Focus','Growth','Calm'];
function validateCategory(value) { if (!categories.includes(value)) throw new Error('Invalid category'); return value; }
function validateQuote(value) { if(typeof value !== 'string' || !value.trim() || value.trim().length > 280) throw new Error('Invalid quote'); return value.trim(); }
module.exports = {validateCategory,validateQuote};
