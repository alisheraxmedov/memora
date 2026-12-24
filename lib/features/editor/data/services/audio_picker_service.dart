import 'package:file_selector/file_selector.dart';

/// The phone's own file picker, showing audio files only.
interface class AudioPickerService {
  const AudioPickerService();

  static const _audio = XTypeGroup(
    label: 'Musiqa',
    extensions: ['mp3', 'm4a', 'aac', 'wav', 'flac', 'ogg'],
    mimeTypes: ['audio/*'],
    uniformTypeIdentifiers: ['public.audio'],
  );

  Future<({String name, String path})?> pick() async {
    final file = await openFile(acceptedTypeGroups: const [_audio]);
    return file == null ? null : (name: file.name, path: file.path);
  }
}
