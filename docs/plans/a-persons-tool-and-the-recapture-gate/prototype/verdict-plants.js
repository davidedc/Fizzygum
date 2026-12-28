// each row: a file of unit 2, one edit that removes one of its rules, the self-test that must fail
const fs=require('fs'),path=require('path'),{spawnSync}=require('child_process');const T=process.argv[2];
const rows=[
 ['recapture-verdict.js','if (!entries.length && !captureFailures.length) {','if (!of("PIXEL").length && !of("FIX").length && !captureFailures.length) {','recapture-verdict-selftest.js','a suite failure that passes alone is waved through (today\'s rule)'],
 ['recapture-verdict.js',"if (alone.pass) return leftBy ? entry('LEFT_BEHIND', { leftBy }) : entry('SUITE_ONLY');","if (alone.pass) return entry('SUITE_ONLY');",'recapture-verdict-selftest.js','the leaver is not named'],
 ['recapture-verdict.js',"if (pixelRun) return capturedHere ? entry('UNSTABLE', { capturedHere }) :","if (pixelRun) return false ? 0 :",'recapture-verdict-selftest.js','a test mismatching its own fresh capture reads as stale'],
 ['recapture-verdict.js',"if (again && again.pass) return entry('UNSTABLE');","",'recapture-verdict-selftest.js','a test that flips reads as a fault to fix'],
 ['recapture-verdict.js','const needsASecondRun = (alone) => !alone.pass && !isPixelSignal(alone);','const needsASecondRun = () => false;','recapture-verdict-selftest.js','no second run'],
 ['gate-tokens.js',"if (leaver === undefined) leaver = before;","leaver = before;",'gate-tokens-selftest.js','each later victim blames the test just before it'],
 ['gate-tokens.js',"!LEFT_BEHIND_TOKENS.includes(failing.token) || ","",'gate-tokens-selftest.js','any gate token names a leaver'],
 ['gate-tokens.js'," || toldOf === current","",'gate-tokens-selftest.js','said once per line, not once per test'],
];
let bad=0;
for(const [f,a,b,st,what] of rows){const p=path.join(T,'scripts/lib',f),src=fs.readFileSync(p,'utf8');if(src.split(a).length!==2){console.log('NO ANCHOR',f,a);bad++;continue;}
 fs.writeFileSync(p,src.replace(a,()=>b));let r;try{r=spawnSync('node',[path.join(T,'scripts/lib',st)],{encoding:'utf8'});}finally{fs.writeFileSync(p,src);}
 const failed=(r.stdout+r.stderr).split('\n').filter(l=>/^\s*FAIL/.test(l)).map(l=>l.trim());const ok=r.status!==0;if(!ok)bad++;console.log((ok?'BITES ':'SILENT')+' '+what+' — exit '+r.status+(failed[0]?': '+failed.length+' case(s), first: '+failed[0].slice(0,120):''));}
console.log(bad?'NOT PROVEN '+bad:'all '+rows.length+' bite');
