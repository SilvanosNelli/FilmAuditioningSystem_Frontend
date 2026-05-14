import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';
import '../../config/app_theme.dart';
import '../../services/auth_provider.dart';

class TalentEditProfileScreen extends StatefulWidget {
  const TalentEditProfileScreen({super.key});

  @override
  State<TalentEditProfileScreen> createState() => _TalentEditProfileScreenState();
}

class _TalentEditProfileScreenState extends State<TalentEditProfileScreen> {
  final ApiService _api = ApiService();
  bool _loading = true;
  bool _submitting = false;

  // profile fields
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _experiencesCtrl = TextEditingController();
  String? _gender;
  XFile? _profilePicture;

  Map<String, String> _socials = {};
  String? _selectedSocialPlatform;
  final _socialUrlCtrl = TextEditingController();

  // skills fields
  List<Map<String, dynamic>> _availableSkills = [];
  List<Map<String, dynamic>> _talentSkills = [];
  List<Map<String, dynamic>> _filteredSkillSuggestions = [];
  final _skillInputCtrl = TextEditingController();
  bool _addingSkill = false;
  bool _searchingSkills = false;

  @override
  void initState() {
    super.initState();
    _skillInputCtrl.addListener(() => setState(() {}));
    _loadProfile();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _bioCtrl.dispose();
    _experiencesCtrl.dispose();
    _socialUrlCtrl.dispose();
    _skillInputCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    try {
      final profile = await _api.getTalentProfile();
      _nameCtrl.text = profile.name ?? '';
      _ageCtrl.text = profile.age?.toString() ?? '';
      _bioCtrl.text = profile.bio ?? '';
      _experiencesCtrl.text = profile.experiences ?? '';
      _gender = profile.gender;
      // socials from provider's user
      final user = context.read<AuthProvider>().user;
      if (user?.socials != null) {
        _socials = Map<String, String>.from(user!.socials ?? {});
      }
      
      // Load available skills and talent's skills
      final availableSkills = await _api.getAllSkills();
      final talentSkills = await _api.getTalentSkills();
      
      setState(() {
        _availableSkills = availableSkills;
        _talentSkills = talentSkills;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load profile: ${e.toString()}')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _pickProfilePicture() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) setState(() => _profilePicture = picked);
  }

  Future<void> _filterSkillSuggestions(String query) async {
    if (query.isEmpty) {
      setState(() => _filteredSkillSuggestions = []);
      return;
    }

    setState(() => _searchingSkills = true);
    try {
      final filtered = await _api.searchSkills(query);
      setState(() {
        _filteredSkillSuggestions = filtered
            .where((skill) =>
                !_talentSkills.any((ts) => ts['skillId'] == skill['skillId']))
            .toList();
      });
    } catch (e) {
      // If search fails, fallback to local filtering
      final queryLower = query.toLowerCase();
      setState(() {
        _filteredSkillSuggestions = _availableSkills
            .where((skill) =>
                (skill['skillName'] as String)
                    .toLowerCase()
                    .contains(queryLower) &&
                !_talentSkills.any((ts) => ts['skillId'] == skill['skillId']))
            .toList();
      });
    } finally {
      setState(() => _searchingSkills = false);
    }
  }

  Future<void> _addSkill(String skillName) async {
    if (skillName.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a skill name')));
      return;
    }

    setState(() => _addingSkill = true);
    try {
      await _api.addSkillToTalentByName(skillName.trim());
      final updatedSkills = await _api.getTalentSkills();
      setState(() {
        _talentSkills = updatedSkills;
        _skillInputCtrl.clear();
        _filteredSkillSuggestions = [];
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Skill added')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to add skill: ${e.toString()}')));
    } finally {
      setState(() => _addingSkill = false);
    }
  }

  Future<void> _removeSkill(int skillId) async {
    try {
      await _api.removeSkillFromTalent(skillId);
      final updatedSkills = await _api.getTalentSkills();
      setState(() {
        _talentSkills = updatedSkills;
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Skill removed')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to remove skill: ${e.toString()}')));
    }
  }

  Future<void> _save() async {
    if (_submitting) return;
    setState(() => _submitting = true);

    try {
      // if profile picture provided, upload
      String? pictureUrl;
      if (_profilePicture != null) {
        final upload = await _api.uploadMediaAttachment(_profilePicture!, isRegistration: false);
        pictureUrl = upload.url;
      }

      final profileUpdate = <String, dynamic>{};
      if (_nameCtrl.text.trim().isNotEmpty) profileUpdate['name'] = _nameCtrl.text.trim();
      final parsedAge = int.tryParse(_ageCtrl.text.trim());
      if (parsedAge != null) profileUpdate['age'] = parsedAge;
      if (_gender != null) profileUpdate['gender'] = _gender;
      if (_bioCtrl.text.trim().isNotEmpty) profileUpdate['bio'] = _bioCtrl.text.trim();
      if (_experiencesCtrl.text.trim().isNotEmpty) profileUpdate['experiences'] = _experiencesCtrl.text.trim();
      if (pictureUrl != null) profileUpdate['profilePictureUrl'] = pictureUrl;

      if (profileUpdate.isNotEmpty) {
        await _api.updateTalentProfile(profileUpdate);
      }

      // update socials on user
      await _api.updateUserProfile({'socials': _socials});

      // Refresh user in AuthProvider to sync socials changes
      if (mounted) {
        await context.read<AuthProvider>().refreshUser();
      }

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
      Navigator.of(context).pop(true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save profile: ${e.toString()}')));
    } finally {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: GestureDetector(
                        onTap: _pickProfilePicture,
                        child: CircleAvatar(
                          radius: 56,
                          backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                          backgroundImage: _profilePicture != null ? FileImage(
                            File(_profilePicture!.path),
                          ) : null,
                          child: _profilePicture == null
                              ? const Icon(Icons.camera_alt, size: 36)
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacing16),
                    TextField(controller: _nameCtrl, decoration: const InputDecoration(hintText: 'Full Name')),
                    const SizedBox(height: AppTheme.spacing12),
                    TextField(controller: _ageCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Age')),
                    const SizedBox(height: AppTheme.spacing12),
                    DropdownButtonFormField<String>(value: _gender, decoration: const InputDecoration(hintText: 'Gender'), items: ['Male','Female','Other'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(), onChanged: (v) => setState(() => _gender = v)),
                    const SizedBox(height: AppTheme.spacing12),
                    TextField(controller: _bioCtrl, maxLines: 4, decoration: const InputDecoration(hintText: 'Bio')),
                    const SizedBox(height: AppTheme.spacing12),
                    TextField(controller: _experiencesCtrl, maxLines: 3, decoration: const InputDecoration(hintText: 'Works / Experiences')),
                    const SizedBox(height: AppTheme.spacing16),
                    Text('Socials', style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: AppTheme.spacing8),
                    ..._socials.entries.map((e) => ListTile(title: Text(e.key), subtitle: Text(e.value), trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () { setState(() => _socials.remove(e.key)); }))).toList(),
                    const SizedBox(height: AppTheme.spacing8),
                    Row(children: [
                      DropdownButton<String>(
                        hint: const Text('Platform'),
                        value: _selectedSocialPlatform,
                        items: ['YouTube','Instagram','Website','IMDB']
                            .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                            .toList(),
                        onChanged: (v) => setState(() => _selectedSocialPlatform = v),
                      ),
                      const SizedBox(width: AppTheme.spacing8),
                      Expanded(
                        child: TextField(controller: _socialUrlCtrl, decoration: const InputDecoration(hintText: 'https://...')),
                      ),
                      const SizedBox(width: AppTheme.spacing8),
                      ElevatedButton(
                        onPressed: () {
                          final platform = _selectedSocialPlatform;
                          final url = _socialUrlCtrl.text.trim();
                          if (platform == null || url.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select platform and enter URL')));
                            return;
                          }
                          setState(() {
                            _socials[platform] = url;
                            _selectedSocialPlatform = null;
                            _socialUrlCtrl.clear();
                          });
                        },
                        child: const Text('Add'),
                      ),
                    ]),
                    const SizedBox(height: AppTheme.spacing16),
                    Text('Skills', style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: AppTheme.spacing8),
                    if (_talentSkills.isNotEmpty)
                      ..._talentSkills.map((skill) => ListTile(
                        title: Text(skill['skillName'] as String? ?? ''),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => _removeSkill(skill['skillId'] as int),
                        ),
                      )).toList()
                    else
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppTheme.spacing12),
                        child: Text('No skills added yet', style: Theme.of(context).textTheme.bodySmall),
                      ),
                    const SizedBox(height: AppTheme.spacing12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _skillInputCtrl,
                          onChanged: _filterSkillSuggestions,
                          decoration: InputDecoration(
                            hintText: 'Search or add skill',
                          ),
                        ),
                        if (_skillInputCtrl.text.isNotEmpty && !_addingSkill)
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: ElevatedButton(
                              onPressed: () => _addSkill(_skillInputCtrl.text),
                              child: const Text('Add Skill'),
                            ),
                          ),
                        if (_addingSkill)
                          const Padding(
                            padding: EdgeInsets.only(top: 8.0),
                            child: CircularProgressIndicator(),
                          )
                        else if (_searchingSkills)
                          const Padding(
                            padding: EdgeInsets.only(top: 8.0),
                            child: CircularProgressIndicator(),
                          )
                        else if (_filteredSkillSuggestions.isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(top: 8.0),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _filteredSkillSuggestions.length,
                              itemBuilder: (context, index) {
                                final skill = _filteredSkillSuggestions[index];
                                return ListTile(
                                  dense: true,
                                  title: Text(skill['skillName'] as String? ?? ''),
                                  onTap: () {
                                    _skillInputCtrl.text = skill['skillName'] as String? ?? '';
                                    setState(() => _filteredSkillSuggestions = []);
                                  },
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spacing16),
                    ElevatedButton(onPressed: _submitting ? null : _save, child: _submitting ? const CircularProgressIndicator() : const Text('Save')),
                  ],
                ),
              ),
      ),
    );
  }
}

