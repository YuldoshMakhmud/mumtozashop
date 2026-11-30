/// skin_results/{uid} hujjati. Play'dagi eski versiya yozgan formatga mos:
/// skinType, description, recommended, avoid, routine, analyzedAt.
class SkinResultModel {
  final String skinType;
  final String description;
  final List<String> recommended;
  final List<String> avoid;
  final List<String> routine;
  final List<String> shopCategories;
  final bool seeSpecialist;
  final String analyzedAt;

  const SkinResultModel({
    required this.skinType,
    required this.description,
    required this.recommended,
    required this.avoid,
    required this.routine,
    required this.shopCategories,
    required this.seeSpecialist,
    required this.analyzedAt,
  });

  static List<String> _list(dynamic value) =>
      value is List ? value.map((e) => e.toString()).toList() : <String>[];

  factory SkinResultModel.fromJson(Map<String, dynamic> json) {
    return SkinResultModel(
      skinType: (json["skinType"] ?? "").toString(),
      description: (json["description"] ?? "").toString(),
      recommended: _list(json["recommended"]),
      avoid: _list(json["avoid"]),
      routine: _list(json["routine"]),
      shopCategories: _list(json["shopCategories"]),
      seeSpecialist: json["seeSpecialist"] == true,
      analyzedAt: (json["analyzedAt"] ?? "").toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    "skinType": skinType,
    "description": description,
    "recommended": recommended,
    "avoid": avoid,
    "routine": routine,
    "shopCategories": shopCategories,
    "seeSpecialist": seeSpecialist,
    "analyzedAt": analyzedAt,
  };
}
