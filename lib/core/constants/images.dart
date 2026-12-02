import 'package:emas/gen/assets.gen.dart';

class Images{
  static String emasTextIcon = Assets.images.png.icEmasText.path;
  static String verifyIcon = Assets.images.png.icVerify.path;
  static String carIcon = Assets.images.png.icCar.path;
  static String motorcycleIcon = Assets.images.png.icMotorcycle.path;
  static String electronicIcon = Assets.images.png.icElectronic.path;

  /// Ilustrasi halaman "Fitur ini belum tersedia". Ditulis sebagai path biasa
  /// (bukan `Assets.…`) agar tetap compile walau file belum ditambahkan;
  /// halaman menampilkan ikon cadangan bila file tidak ada.
  static const String featureUnavailable = 'assets/images/jpg/feature_unavailable.jpg';
  static String sampleCorrectIdCard = Assets.images.png.sampleCorrectIdcard.path;
  static String placeholderIdCard = Assets.images.png.placeholderIdcard.path;
  static String sampleIncorrectIdCard = Assets.images.png.sampleIncorrectIdcard.path;
  static String accountProcessed = Assets.images.png.accountProccessed.path;

  static String personalIcon = Assets.images.svg.personal.path;
  static String companyIcon = Assets.images.svg.company.path;
  static String cameraIcon = Assets.images.svg.camera.path;
  static String galleryIcon = Assets.images.svg.gallery.path;
  static String nplIcon = Assets.images.svg.icNpl.path;
  static String profileIcon = Assets.images.svg.icUser.path;
  static String transactionIcon = Assets.images.svg.icTransaction.path;
  static String gavelIcon = Assets.images.svg.icGavel.path;
  static String homeIcon = Assets.images.svg.icHome.path;
  static String notificationIcon = Assets.images.svg.icNotif.path;
}
