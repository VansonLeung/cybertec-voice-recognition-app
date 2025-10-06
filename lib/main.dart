import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_speech/google_speech.dart';
import 'package:googlespeech/windows_file_loader.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rxdart/rxdart.dart';
import 'package:record/record.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Debug audio plugins
  print('Initializing audio plugins...');
  try {
    final record = AudioRecorder();
    print('AudioRecorder initialized: ${await record.hasPermission()}');
  } catch (e) {
    print('AudioRecorder FAILED: $e'); // Check console for this error
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Voice Recognition',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
        fontFamily: 'SF Pro',
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
        fontFamily: 'SF Pro',
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const AudioRecognize(),
    );
  }
}

class AudioRecognize extends StatefulWidget {
  const AudioRecognize({super.key});

  @override
  State<StatefulWidget> createState() => _AudioRecognizeState();
}

class _AudioRecognizeState extends State<AudioRecognize> {
  final AudioRecorder _record = AudioRecorder();
  final ScrollController _scrollController = ScrollController();
  bool recognizing = false;
  bool recognizeFinished = false;
  String text = '';
  StreamSubscription<Uint8List>? _audioStreamSubscription;
  BehaviorSubject<List<int>>? _audioStream;
  
  // Language selection - default to English
  String selectedLanguage = 'en-US';
  
  // Available languages
  final Map<String, String> languages = {
    'en-US': 'English',
    'zh-CN': '普通话 (Mandarin)',
    'yue-Hant-HK': '廣東話 (Cantonese)',
    'zh-TW': '國語 (Taiwan)',
  };

  @override
  void dispose() {
    _audioStreamSubscription?.cancel();
    _audioStream?.close();
    _record.dispose();
    _scrollController.dispose();
    super.dispose();
  }
  
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> streamingRecognize() async {
    if (!await _record.hasPermission()) {
      print('Microphone permission denied');
      return;
    }

    _audioStream = BehaviorSubject<List<int>>();
    
    try {
      // Start recording and get audio stream
      final stream = await _record.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: 16000,
          numChannels: 1,
        ),
      );

      _audioStreamSubscription = stream.listen(
        (data) => _audioStream?.add(data.toList()),
        onError: (error) => print('Audio stream error: $error'),
      );

      setState(() {
        recognizing = true;
        // Don't set recognizeFinished to false - preserve existing text
      });

      final serviceAccount = ServiceAccount.fromString(
    await loadServiceAccount()  // Use the new loader
  );
      final speechToText = SpeechToText.viaServiceAccount(serviceAccount);
      final config = _getConfig();

      final responseStream = speechToText.streamingRecognize(
          StreamingRecognitionConfig(config: config, interimResults: true),
          _audioStream!);

      var responseText = text.isEmpty ? '' : text; // Start with existing text

      responseStream.listen((data) {
        final currentText =
            data.results.map((e) => e.alternatives.first.transcript).join('\n');

        if (data.results.first.isFinal) {
          responseText += '\n$currentText';
          setState(() {
            text = responseText;
            recognizeFinished = true;
          });
          // Auto scroll to bottom after final text
          WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
        } else {
          setState(() {
            text = '$responseText\n$currentText';
            recognizeFinished = true;
          });
          // Auto scroll during interim results
          WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
        }
      }, onDone: () {
        setState(() {
          recognizing = false;
        });
      });
    } catch (e) {
      print('Error starting recording: $e');
      setState(() {
        recognizing = false;
      });
    }
  }

  Future<void> stopRecording() async {
    try {
      await _record.stop();
      await _audioStreamSubscription?.cancel();
      await _audioStream?.close();
      setState(() {
        recognizing = false;
      });
    } catch (e) {
      print('Error stopping recording: $e');
    }
  }

  RecognitionConfig _getConfig() => RecognitionConfig(
      encoding: AudioEncoding.LINEAR16,
      model: RecognitionModel.basic,
      enableAutomaticPunctuation: true,
      sampleRateHertz: 16000,
      languageCode: selectedLanguage);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.mic_rounded, size: 24),
            SizedBox(width: 8),
            Text(
              'Voice Recognition',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [
                      Colors.deepPurple.shade900.withOpacity(0.8),
                      Colors.purple.shade800.withOpacity(0.8),
                    ]
                  : [
                      Colors.deepPurple.shade400,
                      Colors.purple.shade300,
                    ],
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [
                    Colors.deepPurple.shade900,
                    Colors.black,
                  ]
                : [
                    Colors.purple.shade50,
                    Colors.white,
                  ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top section with language selector and mic button
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    // Language selector
                    _LanguageSelector(
                      selectedLanguage: selectedLanguage,
                      languages: languages,
                      onLanguageChanged: (String? newLanguage) {
                        if (newLanguage != null && !recognizing) {
                          setState(() {
                            selectedLanguage = newLanguage;
                            text = '';
                            recognizeFinished = false;
                          });
                        }
                      },
                      isDark: isDark,
                      isDisabled: recognizing,
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Animated microphone button (smaller)
                    _AnimatedMicButton(
                      recognizing: recognizing,
                      onPressed: recognizing ? stopRecording : streamingRecognize,
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Status text
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        recognizing ? 'Listening...' : 'Tap to start',
                        key: ValueKey(recognizing),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.primary,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Transcription section (scrollable, takes remaining space)
              if (recognizeFinished)
                Expanded(
                  child: _RecognizeContent(
                    text: text,
                    isDark: isDark,
                    scrollController: _scrollController,
                    onClear: () {
                      setState(() {
                        text = '';
                        recognizeFinished = false;
                      });
                    },
                    onSave: () => _saveText(context),
                    onViewHistory: () => _showHistoryPage(context),
                  ),
                ),
              
              // Developer credit at bottom
              // Developer credit at bottom
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: isDark 
                        ? Colors.deepPurple.shade900.withOpacity(0.3)
                        : Colors.white.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.deepPurple.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.code_rounded,
                        size: 18,
                        color: Colors.deepPurple.shade400,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Developed by CyberTec',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: isDark 
                              ? Colors.white.withOpacity(0.8)
                              : Colors.grey.shade700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  // Save text to local storage
  Future<void> _saveText(BuildContext context) async {
    if (text.isEmpty) return;
    
    try {
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().toString().replaceAll(':', '-').split('.')[0];
      final file = File('${directory.path}/transcription_$timestamp.txt');
      await file.writeAsString(text);
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Saved to: ${file.path}'),
                ),
              ],
            ),
            backgroundColor: Colors.green.shade700,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving file: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }
  
  // Show history page with saved transcriptions
  Future<void> _showHistoryPage(BuildContext context) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final files = Directory(directory.path)
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('.txt') && file.path.contains('transcription_'))
          .toList()
        ..sort((a, b) => b.path.compareTo(a.path)); // Sort by filename (newest first)

      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => _HistoryPage(
              files: files,
              onLoadTranscript: (content) {
                setState(() {
                  text = content;
                  recognizeFinished = true;
                });
                Navigator.pop(context);
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading history: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }
}

class _RecognizeContent extends StatelessWidget {
  final String? text;
  final bool isDark;
  final ScrollController scrollController;
  final VoidCallback onClear;
  final VoidCallback onSave;
  final VoidCallback onViewHistory;

  const _RecognizeContent({
    this.text,
    required this.isDark,
    required this.scrollController,
    required this.onClear,
    required this.onSave,
    required this.onViewHistory,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        decoration: BoxDecoration(
          color: isDark 
              ? Colors.deepPurple.shade900.withOpacity(0.3)
              : Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.deepPurple.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Header with title and action buttons
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.deepPurple.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.format_quote_rounded,
                          color: Colors.deepPurple.shade700,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Transcription',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.deepPurple.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Action buttons (3 buttons now)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onClear,
                          icon: const Icon(Icons.clear_rounded, size: 16),
                          label: const Text('Clear', style: TextStyle(fontSize: 13)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red.shade400,
                            side: BorderSide(color: Colors.red.shade400),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: onViewHistory,
                          icon: const Icon(Icons.history_rounded, size: 16),
                          label: const Text('History', style: TextStyle(fontSize: 13)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange.shade400,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: onSave,
                          icon: const Icon(Icons.save_rounded, size: 16),
                          label: const Text('Save', style: TextStyle(fontSize: 13)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple.shade400,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Scrollable text area
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark 
                        ? Colors.black.withOpacity(0.3)
                        : Colors.purple.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.deepPurple.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      text ?? 'Your speech will appear here...',
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.6,
                        color: isDark 
                            ? Colors.white.withOpacity(0.9)
                            : Colors.grey.shade800,
                        fontWeight: text != null ? FontWeight.w400 : FontWeight.w300,
                        fontStyle: text == null ? FontStyle.italic : FontStyle.normal,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Language Selector Widget
class _LanguageSelector extends StatelessWidget {
  final String selectedLanguage;
  final Map<String, String> languages;
  final ValueChanged<String?> onLanguageChanged;
  final bool isDark;
  final bool isDisabled;

  const _LanguageSelector({
    required this.selectedLanguage,
    required this.languages,
    required this.onLanguageChanged,
    required this.isDark,
    required this.isDisabled,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: isDark 
            ? Colors.deepPurple.shade900.withOpacity(0.3)
            : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.deepPurple.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.language_rounded,
            color: isDisabled 
                ? Colors.grey.shade400
                : Colors.deepPurple.shade400,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedLanguage,
                isExpanded: true,
                isDense: true,
                icon: Icon(
                  Icons.arrow_drop_down_rounded,
                  color: isDisabled 
                      ? Colors.grey.shade400
                      : Colors.deepPurple.shade400,
                ),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: isDisabled
                      ? Colors.grey.shade400
                      : (isDark ? Colors.white : Colors.grey.shade800),
                ),
                dropdownColor: isDark 
                    ? Colors.deepPurple.shade900
                    : Colors.white,
                items: languages.entries.map((entry) {
                  return DropdownMenuItem<String>(
                    value: entry.key,
                    child: Text(
                      entry.value,
                      style: TextStyle(
                        fontSize: 15,
                        color: isDark ? Colors.white : Colors.grey.shade800,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: isDisabled ? null : onLanguageChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Animated Microphone Button Widget
class _AnimatedMicButton extends StatefulWidget {
  final bool recognizing;
  final VoidCallback onPressed;

  const _AnimatedMicButton({
    required this.recognizing,
    required this.onPressed,
  });

  @override
  State<_AnimatedMicButton> createState() => _AnimatedMicButtonState();
}

class _AnimatedMicButtonState extends State<_AnimatedMicButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    
    if (widget.recognizing) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(_AnimatedMicButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.recognizing && !oldWidget.recognizing) {
      _controller.repeat();
    } else if (!widget.recognizing && oldWidget.recognizing) {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onPressed,
      child: SizedBox(
        width: 120,
        height: 120,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // Outer pulsing circle - positioned absolutely
                if (widget.recognizing)
                  Positioned.fill(
                    child: Center(
                      child: Container(
                        width: 100 + (15 * _controller.value),
                        height: 100 + (15 * _controller.value),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.deepPurple.withOpacity(0.1 * (1 - _controller.value)),
                        ),
                      ),
                    ),
                  ),
                // Middle pulsing circle - positioned absolutely
                if (widget.recognizing)
                  Positioned.fill(
                    child: Center(
                      child: Container(
                        width: 90 + (10 * _controller.value),
                        height: 90 + (10 * _controller.value),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.deepPurple.withOpacity(0.2 * (1 - _controller.value)),
                        ),
                      ),
                    ),
                  ),
                // Main button - centered and fixed size
                Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: widget.recognizing
                            ? [Colors.red.shade400, Colors.red.shade600]
                            : [Colors.deepPurple.shade400, Colors.purple.shade600],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: widget.recognizing
                              ? Colors.red.withOpacity(0.4)
                              : Colors.deepPurple.withOpacity(0.4),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      widget.recognizing ? Icons.stop_rounded : Icons.mic_rounded,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// History Page Widget
class _HistoryPage extends StatelessWidget {
  final List<File> files;
  final Function(String) onLoadTranscript;

  const _HistoryPage({
    required this.files,
    required this.onLoadTranscript,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Transcriptions'),
        backgroundColor: isDark
            ? Colors.deepPurple.shade900
            : Colors.deepPurple.shade400,
      ),
      body: files.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 80,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No saved transcriptions',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap "Save" to save your transcriptions',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: files.length,
              itemBuilder: (context, index) {
                final file = files[index];
                final filename = file.path.split('/').last;
                final timestamp = filename
                    .replaceAll('transcription_', '')
                    .replaceAll('.txt', '')
                    .replaceAll('-', ':');

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 2,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () async {
                      try {
                        final content = await file.readAsString();
                        onLoadTranscript(content);
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error loading file: $e'),
                              backgroundColor: Colors.red.shade700,
                            ),
                          );
                        }
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.deepPurple.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.description_rounded,
                              color: Colors.deepPurple.shade700,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  timestamp,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? Colors.white : Colors.grey.shade800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                FutureBuilder<String>(
                                  future: file.readAsString(),
                                  builder: (context, snapshot) {
                                    if (snapshot.hasData) {
                                      final preview = snapshot.data!.length > 100
                                          ? '${snapshot.data!.substring(0, 100)}...'
                                          : snapshot.data!;
                                      return Text(
                                        preview,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey.shade600,
                                        ),
                                      );
                                    }
                                    return const Text('Loading...');
                                  },
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: Colors.grey.shade400,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}