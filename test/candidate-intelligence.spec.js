const assert = require("assert");
const {
  CV_FORMATS,
  resolveEffectiveCvFormat,
  buildCandidateIntelligenceSource,
  candidateIntelligenceSchema
} = require("../src/candidate-intelligence");

assert.equal(resolveEffectiveCvFormat({}), CV_FORMATS.STANDARD);
assert.equal(
  resolveEffectiveCvFormat({ client: { brandedCvFormat: CV_FORMATS.INTELLIGENCE_REPORT } }),
  CV_FORMATS.INTELLIGENCE_REPORT
);
assert.equal(
  resolveEffectiveCvFormat({ client: { brandedCvFormat: CV_FORMATS.INTELLIGENCE_REPORT }, job: { brandedCvFormat: CV_FORMATS.STANDARD } }),
  CV_FORMATS.STANDARD
);
assert.equal(
  resolveEffectiveCvFormat({ client: { brandedCvFormat: CV_FORMATS.STANDARD }, job: { brandedCvFormat: CV_FORMATS.INTELLIGENCE_REPORT } }),
  CV_FORMATS.INTELLIGENCE_REPORT
);

const source = buildCandidateIntelligenceSource({
  candidate: { name: "Asha Patel", email: "private@example.com", phone: "9999999999", current_ctc: "25 LPA", skills: ["Java", "AWS"] },
  assessment: { candidateName: "Asha Patel", totalExperience: "6 years", answers: [{ question: "Project", answer: "Built platform APIs" }] },
  job: { title: "Backend Engineer", jobDescription: "Build reliable APIs" }
});

assert.equal(source.candidate.name, "Asha Patel");
assert.equal(source.candidate.email, undefined);
assert.equal(source.candidate.currentCtc, undefined);
assert.equal(source.job.title, "Backend Engineer");
assert.equal(typeof source.fingerprint, "string");
assert.equal(candidateIntelligenceSchema().type, "object");

console.log("candidate-intelligence.spec.js: passed");
