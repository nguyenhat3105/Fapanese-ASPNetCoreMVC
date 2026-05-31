using Fapanese.Services.Interfaces;
using System.Diagnostics;
using System.Text.Json;

namespace Fapanese.Services.Implementations
{
    public class SpeechToTextService : ISpeechToTextService
    {
        private readonly string _subscriptionKey;
        private readonly string _region;
        private readonly HttpClient _httpClient;
        private readonly ILogger<SpeechToTextService> _logger;

        public SpeechToTextService(IConfiguration config, HttpClient httpClient, ILogger<SpeechToTextService> logger)
        {
            _subscriptionKey = config["Azure:Speech:Key"] ?? throw new InvalidOperationException("Azure Speech Key not configured");
            _region = config["Azure:Speech:Region"] ?? "eastasia";
            _httpClient = httpClient;
            _logger = logger;

            _httpClient.DefaultRequestHeaders.Add("Ocp-Apim-Subscription-Key", _subscriptionKey);
        }

        public async Task<string> RecognizeAsync(Stream audioStream, string language = "ja-JP")
        {
            try
            {
                var languageCode = GetLanguageCode(language);
                var content = new StreamContent(audioStream);
                content.Headers.ContentType = new System.Net.Http.Headers.MediaTypeHeaderValue("audio/wav");

                var response = await _httpClient.PostAsync(
                    $"https://{_region}.stt.speech.microsoft.com/speech/recognition/conversation/cognitiveservices/v1?language={languageCode}",
                    content);

                response.EnsureSuccessStatusCode();
                var responseText = await response.Content.ReadAsStringAsync();
                
                using (var doc = JsonDocument.Parse(responseText))
                {
                    var root = doc.RootElement;
                    if (root.TryGetProperty("RecognitionStatus", out var status) && status.GetString() == "Success")
                    {
                        if (root.TryGetProperty("DisplayText", out var displayText))
                            return displayText.GetString() ?? "";
                    }
                }

                return "";
            }
            catch (Exception ex)
            {
                _logger.LogError($"Error recognizing speech: {ex.Message}");
                throw;
            }
        }

        public async Task<string> RecognizeFromFileAsync(IFormFile audioFile, string language = "ja-JP")
        {
            try
            {
                using (var stream = audioFile.OpenReadStream())
                {
                    return await RecognizeAsync(stream, language);
                }
            }
            catch (Exception ex)
            {
                _logger.LogError($"Error recognizing audio from file: {ex.Message}");
                throw;
            }
        }

        public async Task<string> RecognizeUploadedAudioAsync(IFormFile audioFile, string language = "ja-JP")
        {
            if (audioFile == null || audioFile.Length == 0)
                return string.Empty;

            var ext = Path.GetExtension(audioFile.FileName);
            if (string.Equals(ext, ".wav", StringComparison.OrdinalIgnoreCase))
                return await RecognizeFromFileAsync(audioFile, language);

            var ffmpeg = ResolveFfmpegPath();
            if (string.IsNullOrWhiteSpace(ffmpeg))
                return await RecognizeFromFileAsync(audioFile, language);

            var inputPath = Path.Combine(Path.GetTempPath(), $"fapanese-audio-{Guid.NewGuid():N}{ext}");
            var wavPath = Path.Combine(Path.GetTempPath(), $"fapanese-audio-{Guid.NewGuid():N}.wav");

            try
            {
                await using (var fs = File.Create(inputPath))
                    await audioFile.CopyToAsync(fs);

                var psi = new ProcessStartInfo
                {
                    FileName = ffmpeg,
                    Arguments = $"-y -i \"{inputPath}\" -ar 16000 -ac 1 -f wav \"{wavPath}\"",
                    RedirectStandardError = true,
                    RedirectStandardOutput = true,
                    UseShellExecute = false,
                    CreateNoWindow = true
                };

                using var process = Process.Start(psi)
                    ?? throw new InvalidOperationException("Cannot start ffmpeg.");
                await process.WaitForExitAsync();

                if (process.ExitCode != 0 || !File.Exists(wavPath) || new FileInfo(wavPath).Length == 0)
                {
                    var error = await process.StandardError.ReadToEndAsync();
                    throw new InvalidOperationException("FFmpeg convert failed: " + error);
                }

                await using var wav = File.OpenRead(wavPath);
                return await RecognizeAsync(wav, language);
            }
            finally
            {
                try { if (File.Exists(inputPath)) File.Delete(inputPath); } catch { }
                try { if (File.Exists(wavPath)) File.Delete(wavPath); } catch { }
            }
        }

        private static string? ResolveFfmpegPath()
        {
            var candidates = new[]
            {
                @"C:\ProgramData\chocolatey\bin\ffmpeg.exe",
                @"C:\ffmpeg\bin\ffmpeg.exe",
                "ffmpeg"
            };

            return candidates.FirstOrDefault(path =>
                path == "ffmpeg" || File.Exists(path));
        }

        private string GetLanguageCode(string language)
        {
            return language switch
            {
                "ja-JP" => "ja-JP",
                "en-US" => "en-US",
                "vi-VN" => "vi-VN",
                _ => "ja-JP"
            };
        }
    }
}
