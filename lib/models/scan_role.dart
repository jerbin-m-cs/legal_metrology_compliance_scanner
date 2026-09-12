/// Which role initiated a scan.
enum ScanRole {
  consumer,
  inspector;

  String get label {
    switch (this) {
      case ScanRole.consumer:
        return 'Consumer';
      case ScanRole.inspector:
        return 'Inspector';
    }
  }
}