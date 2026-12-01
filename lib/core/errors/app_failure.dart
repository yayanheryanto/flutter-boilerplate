import 'package:equatable/equatable.dart';

/// Kegagalan yang sudah diterjemahkan dari exception/HTTP error
/// (lihat `ErrorMapper`). [message] siap ditampilkan ke user.
abstract class AppFailure extends Equatable {
  final String message;
  final int? statusCode;

  /// Kode error dari backend yang bisa dibaca mesin, mis. `OTP_EXPIRED`,
  /// `ACCOUNT_NOT_VERIFIED`. Pakai ini — bukan [statusCode] atau teks
  /// [message] — untuk bercabang bila satu status punya beberapa sebab.
  final String? code;

  const AppFailure({
    required this.message,
    this.statusCode,
    this.code,
  });

  @override
  List<Object?> get props => [message, statusCode, code];
}

/// 400 dan error server lain yang tidak punya kelas khusus (termasuk 5xx).
class ServerFailure extends AppFailure {
  const ServerFailure({
    super.message = 'Terjadi gangguan pada server. Coba lagi nanti.',
    super.statusCode,
    super.code,
  });
}

class NetworkFailure extends AppFailure {
  const NetworkFailure({
    super.message = 'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.',
    super.statusCode,
    super.code,
  });
}

class CacheFailure extends AppFailure {
  const CacheFailure({
    required super.message,
    super.statusCode,
    super.code,
  });
}

/// 401 — belum login, sesi berakhir, atau kredensial salah.
class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure({
    super.message = 'Sesi Anda telah berakhir. Silakan masuk kembali.',
    super.statusCode = 401,
    super.code,
  });
}

/// 403 — dikenali tapi tidak diizinkan (mis. akun belum terverifikasi).
class ForbiddenFailure extends AppFailure {
  const ForbiddenFailure({
    super.message = 'Anda tidak memiliki akses untuk melakukan aksi ini.',
    super.statusCode = 403,
    super.code,
  });
}

class NotFoundFailure extends AppFailure {
  const NotFoundFailure({
    super.message = 'Data tidak ditemukan.',
    super.statusCode = 404,
    super.code,
  });
}

/// 409 — data bentrok, mis. sudah terdaftar.
class ConflictFailure extends AppFailure {
  const ConflictFailure({
    super.message = 'Data sudah ada atau bentrok dengan data lain.',
    super.statusCode = 409,
    super.code,
  });
}

/// 422 (atau 400 yang membawa `errors`) — input tidak valid.
/// [errors] berisi pesan per field: `{ "phone": ["Nomor handphone sudah terdaftar"] }`.
class ValidationFailure extends AppFailure {
  final Map<String, List<String>>? errors;

  const ValidationFailure({
    super.message = 'Data yang dikirim tidak valid.',
    super.statusCode = 422,
    super.code,
    this.errors,
  });

  @override
  List<Object?> get props => [message, statusCode, code, errors];
}

/// 429 — terlalu banyak permintaan / percobaan.
class TooManyRequestsFailure extends AppFailure {
  const TooManyRequestsFailure({
    super.message = 'Terlalu banyak permintaan. Coba lagi beberapa saat lagi.',
    super.statusCode = 429,
    super.code,
  });
}

class TimeoutFailure extends AppFailure {
  const TimeoutFailure({
    super.message = 'Koneksi ke server terlalu lama. Coba lagi.',
    super.statusCode,
    super.code,
  });
}

class UnknownFailure extends AppFailure {
  const UnknownFailure({
    super.message = 'Terjadi kesalahan. Coba lagi.',
    super.statusCode,
    super.code,
  });
}
