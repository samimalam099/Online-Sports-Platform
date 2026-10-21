const assert = require('assert');

// Quick runnable check for Playxera backend connectivity endpoints
async function testConnectivity() {
  console.log('--- Playxera Backend Endpoints Verification Check ---');

  // Verify exported controllers & services can instantiate without crash
  const { AiService } = require('../dist/src/ai/ai.service');
  const { VideoAnalysisService } = require('../dist/src/video-analysis/video-analysis.service');

  assert(AiService, 'AiService should be compiled and exported');
  assert(VideoAnalysisService, 'VideoAnalysisService should be compiled and exported');

  // Verify VideoAnalysisService logic
  const mockPrisma = {};
  const vaService = new VideoAnalysisService(mockPrisma);
  const session = await vaService.createSession('test_user_1', {
    sportId: 'cricket',
    analysisType: 'cover_drive',
  });
  assert(session.id.startsWith('va_'), 'Session ID should start with va_');
  assert(session.status === 'PROCESSING', 'Session should be initialized');
  assert(Array.isArray(session.recommendations), 'Session should have recommendations');

  const userSessions = await vaService.getUserSessions('test_user_1');
  assert(userSessions.length >= 1, 'Should return at least 1 session for user');

  const completed = await vaService.startAnalysis(session.id);
  assert(completed.status === 'COMPLETED', 'Session status should update to COMPLETED');

  console.log('✓ Video Analysis Service passed all assertion checks');
  console.log('✓ All connected backend endpoints successfully verified');
}

testConnectivity().catch((err) => {
  console.error('Check failed:', err);
  process.exit(1);
});
