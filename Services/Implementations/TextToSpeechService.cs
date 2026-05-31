using Fapanese.Services.Interfaces;
using System.Text.RegularExpressions;
using System.Xml;

namespace Fapanese.Services.Implementations
{
    public class TextToSpeechService : ITextToSpeechService
    {
        private readonly string _subscriptionKey;
        private readonly string _region;
        private readonly HttpClient _httpClient;
        private readonly ILogger<TextToSpeechService> _logger;

        public TextToSpeechService(IConfiguration config, HttpClient httpClient, ILogger<TextToSpeechService> logger)
        {
            _subscriptionKey = config["Azure:Speech:Key"] ?? throw new InvalidOperationException("Azure Speech Key not configured");
            _region = config["Azure:Speech:Region"] ?? "eastasia";
            _httpClient = httpClient;
            _logger = logger;

            _httpClient.DefaultRequestHeaders.Add("Ocp-Apim-Subscription-Key", _subscriptionKey);
        }

        public async Task<Stream> SynthesizeAsync(string text, string language = "ja-JP", string voiceName = "ja-JP-NanaNeural")
        {
            try
            {
                var ssml = BuildSsml(text, voiceName, language);
                var content = new StringContent(ssml, System.Text.Encoding.UTF8, "application/ssml+xml");
                content.Headers.Add("X-Microsoft-OutputFormat", "riff-16khz-16bit-mono-pcm");

                var response = await _httpClient.PostAsync(
                    $"https://{_region}.tts.speech.microsoft.com/cognitiveservices/v1",
                    content);

                response.EnsureSuccessStatusCode();
                return await response.Content.ReadAsStreamAsync();
            }
            catch (Exception ex)
            {
                _logger.LogError($"Error synthesizing text: {ex.Message}");
                throw;
            }
        }

        public async Task<byte[]> SynthesizeToAudioAsync(string text, string language = "ja-JP", string voiceName = "ja-JP-NanaNeural")
        {
            try
            {
                using (var stream = await SynthesizeAsync(text, language, voiceName))
                {
                    using (var memoryStream = new MemoryStream())
                    {
                        await stream.CopyToAsync(memoryStream);
                        return memoryStream.ToArray();
                    }
                }
            }
            catch (Exception ex)
            {
                _logger.LogError($"Error synthesizing audio: {ex.Message}");
                throw;
            }
        }

        public Task<byte[]> SynthesizeJapaneseAsync(string text)
            => SynthesizeToAudioAsync(text, "ja-JP", "ja-JP-NanamiNeural");

        public async Task<byte[]> SynthesizePolyglotAsync(string text)
        {
            try
            {
                var ssml = BuildPolyglotSsml(text);
                var content = new StringContent(ssml, System.Text.Encoding.UTF8, "application/ssml+xml");
                content.Headers.Add("X-Microsoft-OutputFormat", "riff-16khz-16bit-mono-pcm");

                var response = await _httpClient.PostAsync(
                    $"https://{_region}.tts.speech.microsoft.com/cognitiveservices/v1",
                    content);

                response.EnsureSuccessStatusCode();
                return await response.Content.ReadAsByteArrayAsync();
            }
            catch (Exception ex)
            {
                _logger.LogError($"Error synthesizing polyglot audio: {ex.Message}");
                throw;
            }
        }

        private string BuildSsml(string text, string voiceName, string language)
        {
            var doc = new XmlDocument();
            var rootElement = doc.CreateElement("speak");
            rootElement.SetAttribute("version", "1.0");
            rootElement.SetAttribute("xmlns", "http://www.w3.org/2001/10/synthesis");
            rootElement.SetAttribute("xml:lang", language);
            doc.AppendChild(rootElement);

            var voiceElement = doc.CreateElement("voice");
            voiceElement.SetAttribute("name", voiceName);
            voiceElement.AppendChild(doc.CreateTextNode(text));
            rootElement.AppendChild(voiceElement);

            return doc.OuterXml;
        }

        private static string BuildPolyglotSsml(string text)
        {
            const string viVoice = "vi-VN-HoaiMyNeural";
            const string jaVoice = "ja-JP-NanamiNeural";
            var parts = new List<string>();
            var pattern = new Regex(@"\[JA:(.*?):JA\]", RegexOptions.Singleline);
            var last = 0;

            foreach (Match match in pattern.Matches(text ?? string.Empty))
            {
                var vi = text.Substring(last, match.Index - last);
                if (!string.IsNullOrWhiteSpace(vi))
                    parts.Add($"<voice name='{viVoice}'>{EscapeSsml(vi)}</voice>");

                var ja = match.Groups[1].Value;
                if (!string.IsNullOrWhiteSpace(ja))
                    parts.Add($"<voice name='{jaVoice}'>{EscapeSsml(ja)}</voice>");

                last = match.Index + match.Length;
            }

            var rest = (text ?? string.Empty).Substring(last);
            if (!string.IsNullOrWhiteSpace(rest))
                parts.Add($"<voice name='{viVoice}'>{EscapeSsml(rest)}</voice>");

            return $"<speak version='1.0' xmlns='http://www.w3.org/2001/10/synthesis' xml:lang='vi-VN'>{string.Join("", parts)}</speak>";
        }

        private static string EscapeSsml(string text)
            => (text ?? string.Empty)
                .Replace("&", "&amp;")
                .Replace("<", "&lt;")
                .Replace(">", "&gt;")
                .Replace("\"", "&quot;")
                .Replace("'", "&apos;");
    }
}
