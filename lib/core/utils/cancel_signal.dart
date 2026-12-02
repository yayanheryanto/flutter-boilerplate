/// Sinyal pembatalan yang tidak bergantung pada library HTTP, agar domain &
/// presentation bisa membatalkan request tanpa mengenal `CancelToken` Dio.
///
/// Pemakaian: cubit membuat [CancelSignal] untuk request yang hasilnya hanya
/// berguna bagi halaman itu (mis. upload OCR, search), lalu memanggil
/// [cancel] di `close()`. Repository menerjemahkannya ke `CancelToken`.
///
/// Jangan dipakai untuk request yang harus selesai walau halaman ditutup
/// (login, submit, logout): membatalkan di aplikasi tidak membatalkan proses
/// di server.
class CancelSignal {
  bool _isCancelled = false;
  final List<void Function()> _listeners = [];

  bool get isCancelled => _isCancelled;

  void cancel() {
    if (_isCancelled) return;
    _isCancelled = true;
    for (final listener in List.of(_listeners)) {
      listener();
    }
    _listeners.clear();
  }

  /// Dipanggil saat [cancel]; langsung dipanggil bila sudah dibatalkan.
  void onCancel(void Function() listener) {
    if (_isCancelled) {
      listener();
    } else {
      _listeners.add(listener);
    }
  }
}
