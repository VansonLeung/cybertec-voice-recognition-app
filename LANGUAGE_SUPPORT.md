# 🌐 Language Support Guide

## Supported Languages for Speech-to-Text

Your app now supports multiple languages for speech recognition:

### 1. **English (en-US)** 🇺🇸
- Language code: `en-US`
- Best for: American English

### 2. **普通话 (Mandarin Chinese)** 🇨🇳
- Language code: `zh-CN`
- Best for: Simplified Chinese / Mainland China Mandarin
- Google Speech API optimized for Putonghua

### 3. **廣東話 (Cantonese)** 🇭🇰
- Language code: `yue-Hant-HK`
- Best for: Hong Kong Cantonese
- Traditional Chinese characters

### 4. **國語 (Taiwan Mandarin)** 🇹🇼
- Language code: `zh-TW`
- Best for: Traditional Chinese / Taiwan Mandarin

## How to Use

### Selecting a Language:
1. Launch the app
2. At the top of the screen, you'll see a language selector dropdown
3. Tap the dropdown and select your desired language
4. The selection shows both the native name and language
5. Tap the microphone button to start recording in the selected language

### Important Notes:

#### ⚠️ Language Selection Restrictions:
- **Cannot change language while recording** - The dropdown is disabled during active recording
- Stop recording first, then select a new language
- Previous transcription is cleared when changing languages

#### 🎯 Best Practices:

1. **For Putonghua (普通话):**
   - Select "普通话 (Mandarin)" option
   - Speak clearly in Mandarin Chinese
   - Uses simplified Chinese characters
   - Best for users in Mainland China

2. **For Cantonese (廣東話):**
   - Select "廣東話 (Cantonese)" option
   - Speak in Cantonese
   - Uses traditional Chinese characters
   - Optimized for Hong Kong pronunciation

3. **For Taiwan Mandarin (國語):**
   - Select "國語 (Taiwan)" option
   - Uses traditional Chinese characters
   - Optimized for Taiwan Mandarin pronunciation

#### 🔧 Technical Details:

**Language Codes Used:**
```dart
'en-US'         // English (United States)
'zh-CN'         // Chinese - Simplified (China) - Putonghua
'yue-Hant-HK'   // Cantonese - Traditional (Hong Kong)
'zh-TW'         // Chinese - Traditional (Taiwan)
```

**Google Cloud Speech-to-Text API:**
- The app uses Google Cloud Speech-to-Text API
- Automatic punctuation is enabled for all languages
- Sample rate: 16000 Hz
- Encoding: LINEAR16 PCM
- Model: Basic model (optimized for general use)

#### 📊 Recognition Quality:

The quality of recognition depends on:
- Clear speech without background noise
- Proper microphone positioning
- Speaking at a natural pace
- Using standard pronunciation

#### 🚀 Adding More Languages:

To add additional languages, edit the `languages` map in `main.dart`:

```dart
final Map<String, String> languages = {
  'en-US': 'English',
  'zh-CN': '普通话 (Mandarin)',
  'yue-Hant-HK': '廣東話 (Cantonese)',
  'zh-TW': '國語 (Taiwan)',
  // Add more languages here:
  'ja-JP': '日本語 (Japanese)',
  'ko-KR': '한국어 (Korean)',
  'es-ES': 'Español (Spanish)',
};
```

For a complete list of supported language codes, see:
[Google Cloud Speech-to-Text Language Support](https://cloud.google.com/speech-to-text/docs/languages)

#### 💡 Tips for Best Results:

1. **Minimize Background Noise** - Record in a quiet environment
2. **Speak Clearly** - Natural pace, clear pronunciation
3. **Good Microphone** - Use quality microphone or hold device close
4. **Stable Connection** - Ensure good internet connectivity
5. **Select Correct Language** - Always select the language you'll be speaking

## UI Features

### Language Selector Design:
- 🎨 Beautiful rounded dropdown with language icon
- 🌓 Adapts to light/dark theme
- 🔒 Disabled state while recording (grayed out)
- 🌐 Shows language names in native script
- ✨ Smooth transitions and professional styling

### Visual Feedback:
- Language icon changes color when disabled
- Dropdown text grays out during recording
- Border accent matches app theme
- Shadow effects for depth

---

**Made with ❤️ - Supporting multiple languages for global accessibility!**
