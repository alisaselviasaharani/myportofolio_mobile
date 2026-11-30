import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/data/portfolio_store.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/theme/ocean_theme.dart';
import 'package:myportofolio_mobile/utils/notify.dart';
import 'package:myportofolio_mobile/utils/snackbar.dart';
import 'package:myportofolio_mobile/utils/validators.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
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

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({
    super.key,
    this.popOnSuccess = false,
    this.experience,
  });

  final Experience? experience;

  final bool popOnSuccess;

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  static const int _positionMaxLength = 255;
  static const int _companyMaxLength = 100;
  static const int _descriptionMaxLength = 500;
  static const int _periodMaxLength = 50;
  static const int _linkMaxLength = 500;

  static const List<String> _types = [
    'Full-time',
    'Part-time',
    'Internship',
    'Freelance',
    'Volunteer',
  ];

  final _formKey = GlobalKey<FormState>();
  final _positionController = TextEditingController();
  final _companyController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _periodController = TextEditingController();
  final _linkController = TextEditingController();

  String _type = _types.first;
  bool _isSubmitting = false;

  bool get _isEditing => widget.experience != null;

  // tipe dari server yang tidak ada di daftar tetap ditampilkan
  List<String> get _typeOptions =>
      _types.contains(_type) ? _types : [..._types, _type];

  @override
  void initState() {
    super.initState();
    final e = widget.experience;
    if (e != null) {
      _positionController.text = e.position;
      _companyController.text = e.company;
      _descriptionController.text = e.description;
      _periodController.text = e.period;
      _linkController.text = e.link;
      _type = e.type;
    }
  }

  @override
  void dispose() {
    _positionController.dispose();
    _companyController.dispose();
    _descriptionController.dispose();
    _periodController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  // validasi, pastikan login, lalu POST ke API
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

    final newExperience = Experience(
      position: _positionController.text.trim(),
      company: _companyController.text.trim(),
      description: _descriptionController.text.trim(),
      type: _type,
      period: _periodController.text.trim(),
      link: _linkController.text.trim(),
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      final original = widget.experience;
      final created = original == null
          ? await apiClient.createExperience(newExperience, token: token)
          : await apiClient.updateExperience(
              Experience(
                id: original.id,
                position: newExperience.position,
                company: newExperience.company,
                description: newExperience.description,
                type: newExperience.type,
                period: newExperience.period,
                link: newExperience.link,
              ),
              token: token,
            );
      if (!mounted) return;
      if (original == null) {
        PortfolioStore.instance.addExperience();
      }
      pushNotification(
        context,
        original == null ? 'Experience ditambahkan' : 'Experience diperbarui',
        '${created.position} di ${created.company}',
      );
      showSummaryDialog(
        context,
        title: _isEditing ? 'Experience Updated!' : 'Experience Saved!',
        items: [
          SummaryItem(
            label: 'Posisi',
            value: created.position,
            icon: Icons.badge_outlined,
          ),
          SummaryItem(
            label: 'Perusahaan',
            value: created.company,
            icon: Icons.business_outlined,
          ),
          SummaryItem(
            label: 'Deskripsi',
            value: created.description,
            icon: Icons.notes_outlined,
          ),
          SummaryItem(
            label: 'Tipe',
            value: created.type,
            icon: Icons.category_outlined,
          ),
          SummaryItem(
            label: 'Periode',
            value: created.period,
            icon: Icons.calendar_today_outlined,
          ),
          SummaryItem(label: 'Tautan', value: created.link, icon: Icons.link),
        ],
        onClosed: () => _finish(created),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        // Token tidak valid/kedaluwarsa: logout lalu minta login ulang.
        await auth.logout();
        if (!mounted) return;
        showInfoSnackBar(context, 'Sesi berakhir. Silakan login kembali.');
        await ensureLoggedIn(context);
      } else if (e.statusCode == 403) {
        // Login valid tetapi bukan superuser: server menolak.
        showInfoSnackBar(context, superuserOnlyMessage);
      } else {
        showInfoSnackBar(
          context,
          'Gagal menyimpan experience (status ${e.statusCode}).',
        );
      }
    } catch (_) {
      if (!mounted) return;
      showInfoSnackBar(
        context,
        'Tidak dapat terhubung ke server. Pastikan backend Django berjalan.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _finish(Experience saved) {
    if (!mounted) return;
    if (_isEditing) {
      Navigator.pop(context, saved);
    } else if (widget.popOnSuccess) {
      Navigator.pop(context, true);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ExperienceListScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: oceanAppBar(
        title: _isEditing ? 'Edit Experience' : 'Add Experience',
      ),
      drawer: const LeftDrawer(selected: DrawerDestination.experience),
      // Disembunyikan saat papan ketik terbuka agar tidak menutupi isian.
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
                      kind: FormKind.experience,
                      title: _isEditing ? 'Edit Experience' : 'Add Experience',
                      subtitle: _isEditing
                          ? 'Update your experience details below.'
                          : 'Fill in your experience details below.',
                    ),
                    FormCard(
                      children: [
                        LabeledField(
                          label: 'Posisi / Jabatan',
                          isRequired: true,
                          child: TextFormField(
                            key: const Key('positionField'),
                            controller: _positionController,
                            maxLength: _positionMaxLength,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                            decoration: oceanInputDecoration(
                              hint: 'Contoh: Backend Developer Intern',
                              prefixIcon: const Icon(Icons.badge_outlined),
                            ),
                            validator: (value) => FormValidators.requiredText(
                              value,
                              fieldName: 'Posisi',
                              maxLength: _positionMaxLength,
                            ),
                          ),
                        ),
                        LabeledField(
                          label: 'Perusahaan / Organisasi',
                          isRequired: true,
                          child: TextFormField(
                            key: const Key('companyField'),
                            controller: _companyController,
                            maxLength: _companyMaxLength,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                            decoration: oceanInputDecoration(
                              hint: 'Nama Perusahaan / Organisasi',
                              prefixIcon: const Icon(Icons.business_outlined),
                            ),
                            validator: (value) => FormValidators.requiredText(
                              value,
                              fieldName: 'Perusahaan / organisasi',
                              maxLength: _companyMaxLength,
                            ),
                          ),
                        ),
                        LabeledField(
                          label: 'Deskripsi Experience',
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
                              hint: 'Ceritakan pekerjaanmu',
                              showCounter: true,
                            ),
                            validator: (value) => FormValidators.requiredText(
                              value,
                              fieldName: 'Deskripsi',
                              maxLength: _descriptionMaxLength,
                            ),
                          ),
                        ),
                        LabeledField(
                          label: 'Tipe Experience',
                          isRequired: true,
                          child: DropdownButtonFormField<String>(
                            key: const Key('typeField'),
                            decoration: oceanInputDecoration(
                              prefixIcon: const Icon(Icons.category_outlined),
                            ),
                            initialValue: _type,
                            items: _typeOptions
                                .map(
                                  (type) => DropdownMenuItem(
                                    value: type,
                                    child: Text(type),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _type = value);
                              }
                            },
                          ),
                        ),
                        LabeledField(
                          label: 'Periode (opsional)',
                          child: TextFormField(
                            key: const Key('periodField'),
                            controller: _periodController,
                            maxLength: _periodMaxLength,
                            textInputAction: TextInputAction.next,
                            decoration: oceanInputDecoration(
                              hint: 'Contoh: Jan 2025 - Des 2025',
                              prefixIcon: const Icon(
                                Icons.calendar_today_outlined,
                              ),
                            ),
                            validator: (value) {
                              if ((value?.trim().length ?? 0) >
                                  _periodMaxLength) {
                                return 'Periode maksimal $_periodMaxLength karakter!';
                              }
                              return null;
                            },
                          ),
                        ),
                        LabeledField(
                          label: 'Tautan Experience (opsional)',
                          child: TextFormField(
                            key: const Key('linkField'),
                            controller: _linkController,
                            maxLength: _linkMaxLength,
                            keyboardType: TextInputType.url,
                            textInputAction: TextInputAction.done,
                            decoration: oceanInputDecoration(
                              hint: 'https://contoh.com',
                              prefixIcon: const Icon(Icons.link),
                            ),
                            validator: (value) => FormValidators.optionalUrl(
                              value,
                              fieldName: 'Tautan',
                              maxLength: _linkMaxLength,
                            ),
                          ),
                        ),
                      ],
                    ),
                    // tombol simpan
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
