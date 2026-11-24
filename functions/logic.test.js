const {test}=require('node:test'); const assert=require('node:assert/strict'); const {validateCategory,validateQuote}=require('./logic');
test('valid category',()=>assert.equal(validateCategory('Focus'),'Focus'));
test('invalid category',()=>assert.throws(()=>validateCategory('other')));
test('quote trim',()=>assert.equal(validateQuote(' hello '),'hello'));
test('reject empty',()=>assert.throws(()=>validateQuote(' ')));
test('reject oversized',()=>assert.throws(()=>validateQuote('a'.repeat(281))));
