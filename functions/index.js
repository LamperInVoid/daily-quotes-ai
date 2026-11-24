const {onCall,HttpsError} = require('firebase-functions/v2/https');
const {defineSecret,defineString} = require('firebase-functions/params');
const {initializeApp} = require('firebase-admin/app');
const {getFirestore,FieldValue} = require('firebase-admin/firestore');
const {validateCategory,validateQuote} = require('./logic');
initializeApp();
const key=defineSecret('OPENROUTER_API_KEY');
const model=defineString('OPENROUTER_MODEL');
const emulatorProvider = process.env.FUNCTIONS_EMULATOR === 'true' &&
  process.env.GCLOUD_PROJECT?.startsWith('demo-') &&
  process.env.QUOTES_TEST_PROVIDER === 'loopback';
const providerUrl = emulatorProvider
  ? 'http://127.0.0.1:5055'
  : 'https://openrouter.ai/api/v1/chat/completions';
exports.dailyQuote=onCall({secrets:[key],timeoutSeconds:60,maxInstances:3},async request=>{
 if(!request.auth) throw new HttpsError('unauthenticated','Sign in required');
 let category; try {category=validateCategory(request.data?.category);} catch {throw new HttpsError('invalid-argument','Invalid category');}
 const db=getFirestore(), day=new Date().toISOString().slice(0,10);
 const ref=db.collection('dailyQuotes').doc(`${day}_${category}`);
 const quota=db.collection('generationQuota').doc(`${request.auth.uid}_${day}`);
 const cached=await db.runTransaction(async tx=>{const doc=await tx.get(ref); if(doc.exists && doc.data().quote)return doc.data().quote; const q=await tx.get(quota); if((q.data()?.count||0)>=4)throw new HttpsError('resource-exhausted','Daily generation limit'); if(doc.exists && Date.now()-doc.data().startedAt<90000)throw new HttpsError('unavailable','Generation in progress'); tx.set(quota,{count:FieldValue.increment(1)},{merge:true}); tx.set(ref,{startedAt:Date.now()}); return null;});
 if(cached)return {quote:cached};
 try {
  const headers = {'Content-Type': 'application/json'};
  if (!emulatorProvider) headers.Authorization = `Bearer ${key.value()}`;
  const response = await fetch(providerUrl, {
   method: 'POST',
   headers,
   body: JSON.stringify({
    model: emulatorProvider ? 'mock' : model.value(),
    messages: [{
     role: 'user',
     content: `Write one original, safe, short inspirational quote about ${category}. No attribution or explanation.`,
    }],
    max_tokens: 100,
   }),
   signal: AbortSignal.timeout(emulatorProvider ? 1500 : 25000),
  });
  if (!response.ok) throw Error('Provider error');
  const data = await response.json();
  const quote = validateQuote(data.choices?.[0]?.message?.content);
  await ref.set({quote, category, day});
  return {quote};
 } catch {
  throw new HttpsError('unavailable', 'Quote provider unavailable');
 }
});
