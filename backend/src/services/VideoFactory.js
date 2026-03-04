const ffmpeg = require('fluent-ffmpeg');
const ffmpegStatic = require('ffmpeg-static');
const axios = require('axios');
const sharp = require('sharp');
const fs = require('fs');
const path = require('path');
const os = require('os');
const { createClient } = require('@supabase/supabase-js');

ffmpeg.setFfmpegPath(ffmpegStatic);

class VideoFactory {
  constructor() {
    if (process.env.SUPABASE_URL && process.env.SUPABASE_SERVICE_KEY) {
      this.supabase = createClient(
        process.env.SUPABASE_URL,
        process.env.SUPABASE_SERVICE_KEY
      );
    }
    this.tmpDir = os.tmpdir();
  }

  // Ken Burns zoom/pan filter — each image gets a slightly different direction
  buildFFmpegFilter(index) {
    const directions = [
      "zoompan=z='zoom+0.001':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=250:s=1280x720",
      "zoompan=z='zoom+0.001':x=0:y=0:d=250:s=1280x720",
      "zoompan=z='zoom+0.001':x='iw-(iw/zoom)':y='ih-(ih/zoom)':d=250:s=1280x720",
    ];
    return directions[index % directions.length];
  }

  generateOutputPath(productId) {
    return path.join(this.tmpDir, `${productId}-${Date.now()}.mp4`);
  }

  async downloadImage(url, destPath) {
    const response = await axios.get(url, { responseType: 'arraybuffer', timeout: 10000 });
    await sharp(Buffer.from(response.data))
      .resize(1280, 720, { fit: 'cover' })
      .jpeg({ quality: 90 })
      .toFile(destPath);
  }

  async generate(productId, imageUrls) {
    const images = imageUrls.slice(0, 5);
    const localPaths = [];

    // Download and resize images
    for (let i = 0; i < images.length; i++) {
      const localPath = path.join(this.tmpDir, `${productId}-img-${i}.jpg`);
      await this.downloadImage(images[i], localPath);
      localPaths.push(localPath);
    }

    const outputPath = this.generateOutputPath(productId);

    await new Promise((resolve, reject) => {
      const cmd = ffmpeg();

      localPaths.forEach((p) => cmd.input(p));

      // Apply Ken Burns to each image, concatenate
      const filterParts = localPaths.map(
        (_, i) => `[${i}:v]${this.buildFFmpegFilter(i)},setpts=PTS-STARTPTS[v${i}]`
      );
      const concatInputs = localPaths.map((_, i) => `[v${i}]`).join('');
      const filterComplex = [
        ...filterParts,
        `${concatInputs}concat=n=${localPaths.length}:v=1:a=0[outv]`,
      ].join('; ');

      cmd
        .complexFilter(filterComplex, ['outv'])
        .outputOptions(['-t 10', '-r 30', '-pix_fmt yuv420p'])
        .output(outputPath)
        .on('end', resolve)
        .on('error', reject)
        .run();
    });

    if (!this.supabase) {
      localPaths.forEach((p) => fs.existsSync(p) && fs.unlinkSync(p));
      fs.existsSync(outputPath) && fs.unlinkSync(outputPath);
      return null;
    }

    // Upload to Supabase Storage
    const videoBuffer = fs.readFileSync(outputPath);
    const storagePath = `videos/${productId}.mp4`;

    const { error } = await this.supabase.storage
      .from('product-media')
      .upload(storagePath, videoBuffer, {
        contentType: 'video/mp4',
        upsert: true,
      });

    if (error) throw error;

    const { data } = this.supabase.storage
      .from('product-media')
      .getPublicUrl(storagePath);

    // Update product with video URL
    await this.supabase
      .from('products')
      .update({ video_url: data.publicUrl })
      .eq('id', productId);

    // Cleanup temp files
    localPaths.forEach((p) => fs.existsSync(p) && fs.unlinkSync(p));
    fs.existsSync(outputPath) && fs.unlinkSync(outputPath);

    console.log(`Video generated for product ${productId}`);
    return data.publicUrl;
  }
}

module.exports = { VideoFactory };
