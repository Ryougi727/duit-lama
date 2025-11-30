class Validators {
  static String? notEmpty(String? v) {
    if (v == null || v.trim().isEmpty) return 'Tidak boleh kosong';
    return null;
  }
}
