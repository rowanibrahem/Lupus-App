import 'package:lupus_app/features/pharmacies/data/models/pharmacy_medicine_model.dart';

class PharmacyChatMessageModel {
  final String id;
  final String text;
  final bool isFromUser;
  final DateTime sentAt;
  final PharmacyMedicineModel? attachedMedicine;

  const PharmacyChatMessageModel({
    required this.id,
    required this.text,
    required this.isFromUser,
    required this.sentAt,
    this.attachedMedicine,
  });
}
