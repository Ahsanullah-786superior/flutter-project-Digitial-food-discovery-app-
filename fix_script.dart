import 'dart:io';

void main() {
  final dir = Directory('lib');
  final files = dir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));
  
  for (final file in files) {
    String content = file.readAsStringSync();
    bool changed = false;
    
    if (content.contains('.withOpacity(')) {
      content = content.replaceAll('.withOpacity(', '.withValues(alpha: ');
      changed = true;
    }
    
    if (content.contains('background:')) {
      // Basic heuristic to replace background property when standard, but let's be careful.
      // app_theme.dart is the main issue.
    }
    
    if (changed) {
      file.writeAsStringSync(content);
    }
  }
}
