import '../shelf/reading_status.dart';

class AccountSettings {
  const AccountSettings({this.dark = false, this.filter, this.photoPath});

  final bool dark;
  final ReadingStatus? filter;
  final String? photoPath;

  factory AccountSettings.fromJson(Map<String, Object?> json) =>
      AccountSettings(
        dark: json['dark'] as bool? ?? false,
        filter: ReadingStatus.values.asNameMap()[json['filter']],
        photoPath: json['photoPath'] as String?,
      );

  Map<String, Object?> toJson() => {
    'dark': dark,
    'filter': filter?.name,
    'photoPath': photoPath,
  };

  AccountSettings copyWith({
    bool? dark,
    ReadingStatus? Function()? filter,
    String? photoPath,
  }) => AccountSettings(
    dark: dark ?? this.dark,
    filter: filter == null ? this.filter : filter(),
    photoPath: photoPath ?? this.photoPath,
  );
}
