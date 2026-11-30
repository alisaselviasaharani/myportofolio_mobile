import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/data/portfolio_store.dart';
import 'package:myportofolio_mobile/models/achievement.dart';
import 'package:myportofolio_mobile/screens/achievement_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/theme/ocean_theme.dart';
import 'package:myportofolio_mobile/utils/notify.dart';
import 'package:myportofolio_mobile/utils/period_format.dart';
import 'package:myportofolio_mobile/utils/snackbar.dart';
import 'package:myportofolio_mobile/utils/validators.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/date_form_field.dart';
import 'package:myportofolio_mobile/widgets/form_card.dart';
import 'package:myportofolio_mobile/widgets/form_header.dart';
import 'package:myportofolio_mobile/widgets/illustrations.dart';
import 'package:myportofolio_mobile/widgets/labeled_field.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/ocean_background.dart';
import 'package:myportofolio_mobile/widgets/ocean_bottom_bar.dart';
import 'package:myportofolio_mobile/widgets/ocean_button.dart';
import 'package:myportofolio_mobile/widgets/summary_dialog.dart';
import 'package:provider/provider.dart';

// form tambah/edit achievement, dikirim ke Django (POST / PATCH)
// kalau periode lama tak bisa dibaca, tanggal dikosongkan
class AchievementFormPage extends StatefulWidget {
  const AchievementFormPage({
    super.key,
    this.popOnSuccess = false,
    this.achievement,
  });

  // null = tambah baru
  final Achievement? achievement;

  final bool popOnSuccess;

  @override
  State<AchievementFormPage> createState() => _AchievementFormPageState();
}

class _AchievementFormPageState extends State<AchievementFormPage> {
  // batas panjang: judul 255, URL 500 (model Django), deskripsi 500
  static const int _titleMaxLength = 255;
  static const int _descriptionMaxLength = 500;
  static const int _imageUrlMaxLength = 500;
  static const AchievementCategory _defaultCategory =
      AchievementCategory.academic;

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();

  AchievementCategory _category = _defaultCategory;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isSubmitting = false;

  bool get _isEditing => widget.achievement != null;

  @override
  void initState() {
    super.initState();
    final a = widget.achievement;
    if (a != null) {
      _titleController.text = a.title;
      _descriptionController.text = a.description;
      _imageUrlController.text = a.imageUrl;
      _category = a.category;
      final period = parsePeriod(a.period);
      if (period != null) {
        _startDate = period.start;
        _startDateController.text = formatDate(period.start);
        _endDate = period.end;
        if (period.end != null) {
          _endDateController.text = formatDate(period.end!);
        }
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await pickDate(
      context,
      initial: isStart ? _startDate : (_endDate ?? _startDate),
      helpText: isStart ? 'Pilih tanggal mulai' : 'Pilih tanggal selesai',
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      if (isStart) {
        _startDate = picked;
        _startDateController.text = formatDate(picked);
      } else {
        _endDate = picked;
        _endDateController.text = formatDate(picked);
      }
    });
  }

  void _clearEndDate() {
    setState(() {
      _endDate = null;
      _endDateController.clear();
    });
  }

  // validasi, cek login, lalu kirim ke Django
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // cuma superuser yang boleh simpan
    final loggedIn = await ensureSuperuser(context);
    if (!loggedIn || !mounted) return;

    final auth = context.read<AuthState>();
    final apiClient = context.read<ApiClient>();
    final token = auth.token;
    if (token == null) return;

    final original = widget.achievement;
    final newAchievement = Achievement(
      id: original?.id,
      title: _titleController.text.trim(),
      // periode lama dipertahankan kalau tanggal kosong
      period: _startDate == null
          ? original!.period
          : formatPeriod(_startDate!, _endDate),
      description: _descriptionController.text.trim(),
      category: _category,
      imageUrl: _imageUrlController.text.trim(),
    );

    Achievement? saved;
    setState(() => _isSubmitting = true);
    try {
      saved = original == null
          ? await apiClient.createAchievement(newAchievement, token: token)
          : await apiClient.updateAchievement(newAchievement, token: token);
      if (!mounted) return;
      if (original == null) {
        PortfolioStore.instance.addAchievement(saved);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        // token tidak valid: logout terus minta login lagi
        await auth.logout();
        if (!mounted) return;
        showInfoSnackBar(context, 'Sesi berakhir. Silakan login kembali.');
        await ensureLoggedIn(context);
      } else if (e.statusCode == 403) {
        // bukan superuser, ditolak server
        showInfoSnackBar(context, superuserOnlyMessage);
      } else {
        showInfoSnackBar(
          context,
          'Gagal menyimpan sertifikasi (status ${e.statusCode}).',
        );
      }
      return;
    } catch (_) {
      if (!mounted) return;
      showInfoSnackBar(
        context,
        'Tidak dapat terhubung ke server. Pastikan backend Django berjalan.',
      );
      return;
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
    final achievement = saved;
    if (!mounted) return;
    pushNotification(
      context,
      _isEditing ? 'Sertifikasi diperbarui' : 'Sertifikasi ditambahkan',
      achievement.title,
    );
    showSummaryDialog(
      context,
      title: _isEditing ? 'Certification Updated!' : 'Certification Saved!',
      items: [
        SummaryItem(
          label: 'Nama Penghargaan',
          value: achievement.title,
          icon: Icons.emoji_events_outlined,
        ),
        SummaryItem(
          label: 'Periode',
          value: achievement.period,
          icon: Icons.calendar_today_outlined,
        ),
        SummaryItem(
          label: 'Kategori',
          value: achievement.category.label,
          icon: Icons.category_outlined,
        ),
        SummaryItem(
          label: 'Deskripsi',
          value: achievement.description,
          icon: Icons.notes_outlined,
        ),
        SummaryItem(
          label: 'URL Gambar',
          value: achievement.imageUrl,
          icon: Icons.image_outlined,
        ),
      ],
      onClosed: () => _finish(achievement),
    );
  }

  // tutup form: edit balik ke detail, tambah balik ke daftar
  void _finish(Achievement saved) {
    if (!mounted) return;
    if (_isEditing) {
      Navigator.pop(context, saved);
    } else if (widget.popOnSuccess) {
      Navigator.pop(context, true);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AchievementListScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: oceanAppBar(
        title: _isEditing ? 'Edit Certification' : 'Add Certification',
      ),
      drawer: const LeftDrawer(selected: DrawerDestination.certification),
      // disembunyikan pas keyboard terbuka
      bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
          ? null
          : const OceanBottomBar(),
      body: OceanBackground(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FormHeader(
                      kind: FormKind.certification,
                      title: _isEditing
                          ? 'Edit Certification'
                          : 'Add Certification',
                      subtitle: _isEditing
                          ? 'Update your certification details below.'
                          : 'Fill in your certification details below.',
                    ),
                    FormCard(
                      children: [
                        LabeledField(
                          label: 'Nama Penghargaan',
                          isRequired: true,
                          child: TextFormField(
                            key: const Key('titleField'),
                            controller: _titleController,
                            maxLength: _titleMaxLength,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: oceanInputDecoration(
                              hint: 'Contoh: Juara 1 Mencintai Diri Sendiri',
                              prefixIcon: const Icon(
                                Icons.emoji_events_outlined,
                              ),
                            ),
                            validator: (value) => FormValidators.requiredText(
                              value,
                              fieldName: 'Nama penghargaan',
                              maxLength: _titleMaxLength,
                            ),
                          ),
                        ),
                        LabeledField(
                          label: 'Deskripsi Penghargaan',
                          isRequired: true,
                          child: TextFormField(
                            key: const Key('descriptionField'),
                            controller: _descriptionController,
                            minLines: 3,
                            maxLines: 5,
                            maxLength: _descriptionMaxLength,
                            keyboardType: TextInputType.multiline,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: oceanInputDecoration(
                              hint: 'Ceritakan penghargaanmu',
                              showCounter: true,
                            ),
                            validator: (value) => FormValidators.requiredText(
                              value,
                              fieldName: 'Deskripsi penghargaan',
                              maxLength: _descriptionMaxLength,
                            ),
                          ),
                        ),
                        LabeledField(
                          label: 'Kategori Penghargaan',
                          isRequired: true,
                          child: DropdownButtonFormField<AchievementCategory>(
                            key: const Key('categoryField'),
                            decoration: oceanInputDecoration(
                              prefixIcon: const Icon(Icons.category_outlined),
                            ),
                            // nilai awal konstan biar reset() balik ke default
                            initialValue: _defaultCategory,
                            items: AchievementCategory.values
                                .map(
                                  (category) => DropdownMenuItem(
                                    value: category,
                                    child: Text(category.label),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _category = value);
                              }
                            },
                          ),
                        ),
                        DateFormField(
                          key: const Key('startDateField'),
                          controller: _startDateController,
                          label: 'Tanggal Mulai',
                          isRequired: true,
                          onTap: () => _pickDate(isStart: true),
                          validator: (_) => _isEditing && _startDate == null
                              ? null
                              : FormValidators.requiredDate(
                                  _startDate,
                                  fieldName: 'Tanggal mulai',
                                ),
                        ),
                        DateFormField(
                          key: const Key('endDateField'),
                          controller: _endDateController,
                          label: 'Tanggal Selesai (opsional)',
                          onTap: () => _pickDate(isStart: false),
                          onClear: _endDate == null ? null : _clearEndDate,
                          clearTooltip: 'Hapus tanggal selesai',
                          validator: (_) =>
                              FormValidators.dateOrder(_startDate, _endDate),
                        ),
                        if (_startDate != null)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: OceanColors.aqua.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Periode: ${formatPeriod(_startDate!, _endDate)}',
                                style: const TextStyle(
                                  color: OceanColors.deep,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        LabeledField(
                          label: 'URL Gambar Penghargaan (opsional)',
                          child: TextFormField(
                            key: const Key('imageUrlField'),
                            controller: _imageUrlController,
                            maxLength: _imageUrlMaxLength,
                            keyboardType: TextInputType.url,
                            textInputAction: TextInputAction.done,
                            decoration: oceanInputDecoration(
                              hint: 'https://contoh.com/gambar.png',
                              prefixIcon: const Icon(Icons.link),
                            ),
                            validator: (value) => FormValidators.optionalUrl(
                              value,
                              fieldName: 'URL gambar',
                              maxLength: _imageUrlMaxLength,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 120),
                      child: _isSubmitting
                          ? const Center(child: CircularProgressIndicator())
                          : OceanButton(
                              label: 'Simpan',
                              icon: Icons.save_outlined,
                              onPressed: _submit,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
