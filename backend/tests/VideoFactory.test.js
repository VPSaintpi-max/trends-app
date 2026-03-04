const { VideoFactory } = require('../src/services/VideoFactory');

describe('VideoFactory', () => {
  test('instantiates without error', () => {
    const factory = new VideoFactory();
    expect(factory).toBeDefined();
  });

  test('buildFFmpegFilter returns a string with zoompan', () => {
    const factory = new VideoFactory();
    const filter = factory.buildFFmpegFilter(0);
    expect(filter).toContain('zoompan');
  });

  test('generateOutputPath returns .mp4 path', () => {
    const factory = new VideoFactory();
    const outputPath = factory.generateOutputPath('product-123');
    expect(outputPath).toContain('product-123');
    expect(outputPath).toMatch(/\.mp4$/);
  });
});
