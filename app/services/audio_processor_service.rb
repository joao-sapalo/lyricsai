class AudioProcessorService
  def initialize(song, start_time: nil, end_time: nil)
    @song = song
    @start_time = start_time
    @end_time = end_time
    @ffmpeg_available = system("which ffmpeg > /dev/null 2>&1")
  end

  def clip_preview
    return nil unless @ffmpeg_available

    output_path = Rails.root.join("tmp", "clips", "#{SecureRandom.uuid}.mp3")
    FileUtils.mkdir_p(File.dirname(output_path))

    command = build_clip_command(output_path)
    system(command)

    output_path.exist? ? output_path : nil
  end

  def extract_waveform
    return nil unless @ffmpeg_available

    output_path = Rails.root.join("tmp", "waveforms", "#{SecureRandom.uuid}.json")
    FileUtils.mkdir_p(File.dirname(output_path))

    command = [
      "ffmpeg", "-i", audio_source,
      "-filter_complex", "aformat=channel_layouts=mono,compand",
      "-f", "null", "-"
    ]

    system(*command)
    nil
  end

  def convert_format(target_format)
    return nil unless @ffmpeg_available

    output_path = Rails.root.join("tmp", "converted", "#{SecureRandom.uuid}.#{target_format}")
    FileUtils.mkdir_p(File.dirname(output_path))

    command = [ "ffmpeg", "-i", audio_source,
               "-vn",
               "-acodec", target_format.to_s,
               "-y", output_path.to_s ]

    system(*command)
    output_path.exist? ? output_path : nil
  end

  def adjust_volume(volume_percentage)
    return nil unless @ffmpeg_available

    output_path = Rails.root.join("tmp", "volume", "#{SecureRandom.uuid}.mp3")
    FileUtils.mkdir_p(File.dirname(output_path))

    volume_factor = volume_percentage.to_f / 100.0
    command = [ "ffmpeg", "-i", audio_source,
               "-filter:a", "volume=#{volume_factor}",
               "-y", output_path.to_s ]

    system(*command)
    output_path.exist? ? output_path : nil
  end

  private

  def audio_source
    @song.audio_file&.url || @song.preview_url
  end

  def build_clip_command(output_path)
    cmd = [ "ffmpeg", "-i", audio_source ]
    cmd += [ "-ss", format_time(@start_time) ] if @start_time
    cmd += [ "-to", format_time(@end_time) ] if @end_time
    cmd += [ "-c", "copy", "-y", output_path.to_s ]
    cmd
  end

  def format_time(milliseconds)
    total_seconds = milliseconds.to_f / 1000.0
    hours = (total_seconds / 3600).to_i
    minutes = ((total_seconds % 3600) / 60).to_i
    seconds = (total_seconds % 60).round(3)
    format("%02d:%02d:%06.3f", hours, minutes, seconds)
  end
end
