import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

/// Takes a photo of the printed date and reads its text (plans.md §8.3).
/// Tests replace it with a fake.
abstract class ExpiryTextReader {
  /// The text on the photo, or null if the user cancelled the camera.
  Future<String?> captureAndRead();
}

class MlKitExpiryTextReader implements ExpiryTextReader {
  @override
  Future<String?> captureAndRead() async {
    final photo = await ImagePicker().pickImage(
      source: ImageSource.camera,
      maxWidth: 2000,
      imageQuality: 90,
    );
    if (photo == null) return null;
    final image = InputImage.fromFilePath(photo.path);

    // The Latin recognizer can't read Nepali numerals (२०८२), so run the
    // Devanagari one too and combine the text.
    // One failing recognizer shouldn't lose the other's text.
    final texts = <String>[];
    Object? error;
    for (final script in [
      TextRecognitionScript.latin,
      TextRecognitionScript.devanagiri,
    ]) {
      final recognizer = TextRecognizer(script: script);
      try {
        texts.add((await recognizer.processImage(image)).text);
      } catch (e) {
        error = e;
      } finally {
        await recognizer.close();
      }
    }
    if (texts.isEmpty && error != null) throw error;
    return texts.join('\n');
  }
}

final expiryTextReaderProvider = Provider<ExpiryTextReader>(
  (ref) => MlKitExpiryTextReader(),
);
