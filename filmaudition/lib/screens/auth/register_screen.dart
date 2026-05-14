import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../services/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  String? _selectedRole; // 'TALENT' or 'FILMMAKER'

  @override
  Widget build(BuildContext context) {
    if (_selectedRole == null) {
      return _buildRoleSelection();
    } else if (_selectedRole == 'TALENT') {
      return TalentRegistrationScreen(
        onBack: () => setState(() => _selectedRole = null),
      );
    } else {
      return FilmmakerRegistrationScreen(
        onBack: () => setState(() => _selectedRole = null),
      );
    }
  }

  Widget _buildRoleSelection() {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Choose Your Role'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacing24),
          child: Column(
            children: [
              const SizedBox(height: AppTheme.spacing32),
              Text(
                'Join CineFrame',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppTheme.spacing8),
              Text(
                'Choose how you want to use CineFrame',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppTheme.spacing32),

              // Talent Card
              _buildRoleCard(
                icon: Icons.star_outline,
                title: 'I\'m a Talent',
                subtitle: 'Showcase your portfolio and apply for opportunities',
                onTap: () {
                  setState(() => _selectedRole = 'TALENT');
                },
              ),
              const SizedBox(height: AppTheme.spacing16),

              // Filmmaker Card
              _buildRoleCard(
                icon: Icons.movie_creation_outlined,
                title: 'I\'m a Filmmaker',
                subtitle: 'Create auditions and find talented individuals',
                onTap: () {
                  setState(() => _selectedRole = 'FILMMAKER');
                },
              ),

              const Spacer(),

              // Back to login
              Padding(
                padding: const EdgeInsets.only(bottom: AppTheme.spacing24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account? ',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Sign In'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacing20),
          child: SizedBox(
            width: double.infinity,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 40, color: AppTheme.primaryColor),
                  const SizedBox(height: AppTheme.spacing12),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacing8),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TalentRegistrationScreen extends StatefulWidget {
  final VoidCallback onBack;

  const TalentRegistrationScreen({super.key, required this.onBack});

  @override
  State<TalentRegistrationScreen> createState() =>
      _TalentRegistrationScreenState();
}

class _TalentRegistrationScreenState extends State<TalentRegistrationScreen> {
  int _currentStep = 0;

  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _bioController = TextEditingController();
  final _worksController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Socials and profile picture
  final Map<String, String> _socials = {};
  final TextEditingController _socialUrlController = TextEditingController();
  String? _selectedSocialPlatform;
  XFile? _profilePicture;

  String? _selectedGender;
  final List<String> _worksList = [];
  String? _nameError;
  String? _ageError;
  String? _emailError;
  String? _usernameError;
  String? _passwordError;
  String? _confirmPasswordError;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _bioController.dispose();
    _worksController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacing24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Step ${_currentStep + 1} of 3',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacing8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                    child: LinearProgressIndicator(
                      value: (_currentStep + 1) / 3,
                      minHeight: 4,
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppTheme.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacing24),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacing24,
                ),
                child: _buildStepContent(),
              ),
            ),

            // Navigation buttons
            Padding(
              padding: const EdgeInsets.all(AppTheme.spacing24),
              child: Row(
                children: [
                  if (_currentStep > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _previousStep,
                        child: const Text('Previous'),
                      ),
                    ),
                  if (_currentStep > 0)
                    const SizedBox(width: AppTheme.spacing16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _currentStep < 2 ? _nextStep : _handleRegister,
                      child: Text(_currentStep < 2 ? 'Next' : 'Register'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildStep1();
      case 1:
        return _buildStep2();
      case 2:
        return _buildStep3();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Basic Information',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppTheme.spacing20),
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            hintText: 'Full Name',
            errorText: _nameError,
          ),
        ),
        const SizedBox(height: AppTheme.spacing16),
        TextField(
          controller: _ageController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(hintText: 'Age', errorText: _ageError),
        ),
        const SizedBox(height: AppTheme.spacing16),
        DropdownButtonFormField<String>(
          initialValue: _selectedGender,
          decoration: const InputDecoration(hintText: 'Gender'),
          items: ['Male', 'Female', 'Other'].map((String value) {
            return DropdownMenuItem<String>(value: value, child: Text(value));
          }).toList(),
          onChanged: (String? newValue) {
            setState(() => _selectedGender = newValue);
          },
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Bio & Works', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: AppTheme.spacing20),
        TextField(
          controller: _bioController,
          maxLines: 4,
          decoration: const InputDecoration(hintText: 'Tell us about yourself'),
        ),
        const SizedBox(height: AppTheme.spacing16),
        TextField(
          controller: _worksController,
          decoration: InputDecoration(
            hintText: 'Add a work (enter and tap Add)',
            suffixIcon: IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                if (_worksController.text.isNotEmpty) {
                  setState(() {
                    _worksList.add(_worksController.text);
                    _worksController.clear();
                  });
                }
              },
            ),
          ),
        ),
        const SizedBox(height: AppTheme.spacing12),
        Wrap(
          spacing: AppTheme.spacing8,
          children: _worksList.map((work) {
            return Chip(
              label: Text(work),
              onDeleted: () {
                setState(() => _worksList.remove(work));
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Account Details',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppTheme.spacing20),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(hintText: 'Phone Number'),
        ),
        const SizedBox(height: AppTheme.spacing16),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: 'Email',
            errorText: _emailError,
          ),
        ),
        const SizedBox(height: AppTheme.spacing16),
        TextField(
          controller: _usernameController,
          decoration: InputDecoration(
            hintText: 'Username',
            errorText: _usernameError,
          ),
        ),
        const SizedBox(height: AppTheme.spacing16),
        TextField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            hintText: 'Password',
            errorText: _passwordError,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
        ),
        const SizedBox(height: AppTheme.spacing16),
        TextField(
          controller: _confirmPasswordController,
          obscureText: _obscureConfirm,
          decoration: InputDecoration(
            hintText: 'Confirm Password',
            errorText: _confirmPasswordError,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirm ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
            ),
          ),
        ),
        const SizedBox(height: AppTheme.spacing16),
        // Profile picture picker
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: () async {
                final picker = ImagePicker();
                final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                if (picked != null) setState(() => _profilePicture = picked);
              },
              icon: const Icon(Icons.photo_camera),
              label: const Text('Select Profile Picture'),
            ),
            const SizedBox(width: AppTheme.spacing12),
            if (_profilePicture != null) Text(_profilePicture!.name),
          ],
        ),
        const SizedBox(height: AppTheme.spacing16),
        // Socials input
        Text('Socials (optional)', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: AppTheme.spacing8),
        Row(
          children: [
            DropdownButton<String>(
              hint: const Text('Platform'),
              value: _selectedSocialPlatform,
              items: ['YouTube', 'Instagram', 'Website', 'IMDB']
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedSocialPlatform = v),
            ),
            const SizedBox(width: AppTheme.spacing12),
            Expanded(
              child: TextField(
                controller: _socialUrlController,
                decoration: const InputDecoration(hintText: 'https://'),
              ),
            ),
            const SizedBox(width: AppTheme.spacing8),
            ElevatedButton(
              onPressed: () {
                final platform = _selectedSocialPlatform;
                final url = _socialUrlController.text.trim();
                if (platform != null && url.isNotEmpty) {
                  setState(() {
                    _socials[platform] = url;
                    _socialUrlController.clear();
                    _selectedSocialPlatform = null;
                  });
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spacing12),
        Wrap(
          spacing: AppTheme.spacing8,
          children: _socials.entries.map((e) {
            return Chip(label: Text('${e.key}: ${e.value}'), onDeleted: () {
              setState(() => _socials.remove(e.key));
            });
          }).toList(),
        ),
        const SizedBox(height: AppTheme.spacing8),
        Text(
          'Password requirements: at least 8 characters.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  void _handleRegister() {
    final authProvider = context.read<AuthProvider>();
    final experiences = _worksList.isEmpty ? null : _worksList.join('; ');

    // Clear previous errors
    setState(() {
      _nameError = null;
      _ageError = null;
      _emailError = null;
      _usernameError = null;
      _passwordError = null;
    });

    // Validate required fields according to backend rules
    bool hasError = false;
    final age = int.tryParse(_ageController.text);
    if (_nameController.text.isEmpty) {
      _nameError = 'Name is required';
      hasError = true;
    }
    if (_ageController.text.isEmpty) {
      _ageError = 'Age is required';
      hasError = true;
    } else if (age == null) {
      _ageError = 'Please enter a valid age';
      hasError = true;
    } else if (age < 18) {
      _ageError = 'Must be at least 18 years old';
      hasError = true;
    }

    if (_usernameController.text.length < 3) {
      _usernameError = 'Username must be at least 3 characters';
      hasError = true;
    }

    if (!_emailController.text.contains('@')) {
      _emailError = 'Invalid email address';
      hasError = true;
    }

    if (_passwordController.text.length < 8) {
      _passwordError = 'Password must be at least 8 characters';
      hasError = true;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      _confirmPasswordError = 'Passwords do not match';
      hasError = true;
    }

    if (hasError) {
      setState(() {});
      return;
    }

    authProvider
        .registerTalent(
          name: _nameController.text,
          age: age!,
          gender: _selectedGender ?? 'Other',
          bio: _bioController.text,
          experiences: experiences,
          username: _usernameController.text,
          email: _emailController.text,
          password: _passwordController.text,
          socials: _socials.isEmpty ? null : _socials,
          profilePicture: _profilePicture,
          phone: _phoneController.text.isEmpty ? null : _phoneController.text,
        )
        .then((success) {
          if (!mounted) return;
          if (success) {
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Registered'),
                content: const Text("You've been registered — please login using your credentials."),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false),
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
          } else {
            _applyServerValidationErrors(authProvider.fieldErrors);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  authProvider.errorMessage ?? 'Registration failed',
                ),
              ),
            );
          }
        });
  }

  void _applyServerValidationErrors(Map<String, String> fieldErrors) {
    setState(() {
      _nameError = fieldErrors['name'];
      _ageError = fieldErrors['age'];
      _emailError = fieldErrors['email'];
      _usernameError = fieldErrors['username'];
      _passwordError = fieldErrors['password'];
    });
  }
}

class FilmmakerRegistrationScreen extends StatefulWidget {
  final VoidCallback onBack;

  const FilmmakerRegistrationScreen({super.key, required this.onBack});

  @override
  State<FilmmakerRegistrationScreen> createState() =>
      _FilmmakerRegistrationScreenState();
}

class _FilmmakerRegistrationScreenState
    extends State<FilmmakerRegistrationScreen> {
  int _currentStep = 0;

  final _nameController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _bioController = TextEditingController();
  final _ageController = TextEditingController();
  final _worksController = TextEditingController();
  final List<String> _worksList = [];
  String? _nameError;
  String? _ageError;
  String? _emailError;
  String? _usernameError;
  String? _passwordError;
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String? _confirmPasswordError;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  final _governmentIdController = TextEditingController();
  final _associationIdController = TextEditingController();
  XFile? _governmentDocument;
  XFile? _associationDocument;
  // socials and profile picture
  final Map<String, String> _socials = {};
  final TextEditingController _socialUrlController = TextEditingController();
  String? _selectedSocialPlatform;
  XFile? _profilePicture;
  String? _governmentIdError;
  String? _associationIdError;
  String? _governmentDocumentError;
  String? _associationDocumentError;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _companyNameController.dispose();
    _bioController.dispose();
    _ageController.dispose();
    _worksController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _governmentIdController.dispose();
    _associationIdController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  Future<void> _pickGovernmentDocument() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'gif', 'webp'],
      allowMultiple: false,
    );
    
    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    final xFile = XFile(file.path!, name: file.name);

    setState(() {
      _governmentDocument = xFile;
      _governmentDocumentError = null;
    });
  }

  Future<void> _pickAssociationDocument() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'gif', 'webp'],
      allowMultiple: false,
    );
    
    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    final xFile = XFile(file.path!, name: file.name);

    setState(() {
      _associationDocument = xFile;
      _associationDocumentError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacing24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Step ${_currentStep + 1} of 3',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacing8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                    child: LinearProgressIndicator(
                      value: (_currentStep + 1) / 3,
                      minHeight: 4,
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppTheme.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacing24),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacing24,
                ),
                child: _buildStepContent(),
              ),
            ),

            // Navigation buttons
            Padding(
              padding: const EdgeInsets.all(AppTheme.spacing24),
              child: Row(
                children: [
                  if (_currentStep > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSubmitting ? null : _previousStep,
                        child: const Text('Previous'),
                      ),
                    ),
                  if (_currentStep > 0)
                    const SizedBox(width: AppTheme.spacing16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSubmitting
                          ? null
                          : (_currentStep < 2
                                ? _nextStep
                                : () => _handleRegister()),
                      child: Text(
                        _isSubmitting && _currentStep == 2
                            ? 'Submitting...'
                            : _currentStep < 2
                            ? 'Next'
                            : 'Register',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildStep1();
      case 1:
        return _buildStep2();
      case 2:
        return _buildStep3();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Basic Information',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppTheme.spacing20),
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            hintText: 'Full Name',
            errorText: _nameError,
          ),
        ),
        const SizedBox(height: AppTheme.spacing16),
        TextField(
          controller: _ageController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(hintText: 'Age', errorText: _ageError),
        ),
        const SizedBox(height: AppTheme.spacing16),
        TextField(
          controller: _companyNameController,
          decoration: const InputDecoration(
            hintText: 'Company/Production Name',
          ),
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('About You', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: AppTheme.spacing20),
        TextField(
          controller: _bioController,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Tell us about yourself and your work',
          ),
        ),
        const SizedBox(height: AppTheme.spacing16),
        TextField(
          controller: _worksController,
          decoration: InputDecoration(
            hintText: 'Add a work (enter and tap Add)',
            suffixIcon: IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                if (_worksController.text.isNotEmpty) {
                  setState(() {
                    _worksList.add(_worksController.text.trim());
                    _worksController.clear();
                  });
                }
              },
            ),
          ),
        ),
        const SizedBox(height: AppTheme.spacing12),
        Wrap(
          spacing: AppTheme.spacing8,
          children: _worksList.map((work) {
            return Chip(
              label: Text(work),
              onDeleted: () {
                setState(() => _worksList.remove(work));
              },
            );
          }).toList(),
        ),
        const SizedBox(height: AppTheme.spacing16),
        TextField(
          controller: _governmentIdController,
          decoration: InputDecoration(
            hintText: 'Government ID Number',
            errorText: _governmentIdError,
          ),
        ),
        const SizedBox(height: AppTheme.spacing16),
        TextField(
          controller: _associationIdController,
          decoration: InputDecoration(
            hintText: 'Film Association ID',
            errorText: _associationIdError,
          ),
        ),
        const SizedBox(height: AppTheme.spacing20),
        Text(
          'Verification Documents',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppTheme.spacing12),
        _buildDocumentPicker(
          label: 'Government ID document',
          file: _governmentDocument,
          errorText: _governmentDocumentError,
          onPick: _pickGovernmentDocument,
        ),
        const SizedBox(height: AppTheme.spacing12),
        _buildDocumentPicker(
          label: 'Film association document',
          file: _associationDocument,
          errorText: _associationDocumentError,
          onPick: _pickAssociationDocument,
        ),
      ],
    );
  }

  Widget _buildDocumentPicker({
    required String label,
    required XFile? file,
    required String? errorText,
    required VoidCallback onPick,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: onPick,
          icon: const Icon(Icons.attach_file),
          label: Text(file == null ? label : file.name),
        ),
        if (errorText != null) ...[
          const SizedBox(height: AppTheme.spacing4),
          Text(
            errorText,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Account Details',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppTheme.spacing20),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(hintText: 'Phone Number'),
        ),
        const SizedBox(height: AppTheme.spacing16),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: 'Email',
            errorText: _emailError,
          ),
        ),
        const SizedBox(height: AppTheme.spacing16),
        TextField(
          controller: _usernameController,
          decoration: InputDecoration(
            hintText: 'Username',
            errorText: _usernameError,
          ),
        ),
        const SizedBox(height: AppTheme.spacing16),
        // Profile picture picker
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: () async {
                final picker = ImagePicker();
                final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                if (picked != null) setState(() => _profilePicture = picked);
              },
              icon: const Icon(Icons.photo_camera),
              label: const Text('Select Profile Picture'),
            ),
            const SizedBox(width: AppTheme.spacing12),
            if (_profilePicture != null) Text(_profilePicture!.name),
          ],
        ),
        const SizedBox(height: AppTheme.spacing16),
        // Socials input
        Text('Socials (optional)', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: AppTheme.spacing8),
        Row(
          children: [
            DropdownButton<String>(
              hint: const Text('Platform'),
              value: _selectedSocialPlatform,
              items: ['YouTube', 'Instagram', 'Website', 'IMDB']
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedSocialPlatform = v),
            ),
            const SizedBox(width: AppTheme.spacing12),
            Expanded(
              child: TextField(
                controller: _socialUrlController,
                decoration: const InputDecoration(hintText: 'https://'),
              ),
            ),
            const SizedBox(width: AppTheme.spacing8),
            ElevatedButton(
              onPressed: () {
                final platform = _selectedSocialPlatform;
                final url = _socialUrlController.text.trim();
                if (platform != null && url.isNotEmpty) {
                  setState(() {
                    _socials[platform] = url;
                    _socialUrlController.clear();
                    _selectedSocialPlatform = null;
                  });
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spacing12),
        Wrap(
          spacing: AppTheme.spacing8,
          children: _socials.entries.map((e) {
            return Chip(label: Text('${e.key}: ${e.value}'), onDeleted: () {
              setState(() => _socials.remove(e.key));
            });
          }).toList(),
        ),
        const SizedBox(height: AppTheme.spacing16),
        TextField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            hintText: 'Password',
            errorText: _passwordError,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
        ),
        const SizedBox(height: AppTheme.spacing16),
        TextField(
          controller: _confirmPasswordController,
          obscureText: _obscureConfirm,
          decoration: InputDecoration(
            hintText: 'Confirm Password',
            errorText: _confirmPasswordError,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirm ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
            ),
          ),
        ),
        const SizedBox(height: AppTheme.spacing8),
        Text(
          'Password requirements: at least 8 characters.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Future<void> _handleRegister() async {
    if (_isSubmitting) return;

    final authProvider = context.read<AuthProvider>();
    // Clear previous errors
    setState(() {
      _nameError = null;
      _ageError = null;
      _emailError = null;
      _usernameError = null;
      _passwordError = null;
      _confirmPasswordError = null;
      _governmentIdError = null;
      _associationIdError = null;
      _governmentDocumentError = null;
      _associationDocumentError = null;
    });

    bool hasError = false;
    final age = int.tryParse(_ageController.text);

    if (_nameController.text.trim().isEmpty) {
      _nameError = 'Name is required';
      hasError = true;
    }
    if (age == null) {
      _ageError = 'Age is required';
      hasError = true;
    } else if (age < 18) {
      _ageError = 'Must be at least 18 years old';
      hasError = true;
    }

    if (_usernameController.text.length < 3) {
      _usernameError = 'Username must be at least 3 characters';
      hasError = true;
    }
    if (!_emailController.text.contains('@')) {
      _emailError = 'Invalid email address';
      hasError = true;
    }
    if (_passwordController.text.length < 8) {
      _passwordError = 'Password must be at least 8 characters';
      hasError = true;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      _confirmPasswordError = 'Passwords do not match';
      hasError = true;
    }
    if (_governmentIdController.text.trim().isEmpty) {
      _governmentIdError = 'Government ID is required';
      hasError = true;
    }
    if (_associationIdController.text.trim().isEmpty) {
      _associationIdError = 'Film association ID is required';
      hasError = true;
    }
    if (_governmentDocument == null) {
      _governmentDocumentError = 'Upload a government ID document';
      hasError = true;
    }
    if (_associationDocument == null) {
      _associationDocumentError = 'Upload a film association document';
      hasError = true;
    }

    if (hasError) {
      setState(() {});
      return;
    }

    final experiences = _worksList.isEmpty ? null : _worksList.join('; ');

    setState(() => _isSubmitting = true);

    try {
      final success = await authProvider.registerFilmmaker(
        username: _usernameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        phone: _phoneController.text.isEmpty ? null : _phoneController.text,
        name: _nameController.text.trim(),
        age: age,
        bio: _bioController.text.isEmpty ? null : _bioController.text,
        experiences: experiences,
        governmentIdText: _governmentIdController.text.trim(),
        faIdText: _associationIdController.text.trim(),
        governmentDocument: _governmentDocument!,
        faDocument: _associationDocument!,
        socials: _socials.isEmpty ? null : _socials,
        profilePicture: _profilePicture,
      );

      if (!mounted) return;
      if (success) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Registered'),
            content: const Text('You have been registered. Your filmmaker account will be reviewed by an administrator — please wait for approval and then login.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      } else {
        _applyServerValidationErrors(authProvider.fieldErrors);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.errorMessage ?? 'Registration failed'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _applyServerValidationErrors(Map<String, String> fieldErrors) {
    setState(() {
      _nameError = fieldErrors['name'];
      _ageError = fieldErrors['age'];
      _emailError = fieldErrors['email'];
      _usernameError = fieldErrors['username'];
      _passwordError = fieldErrors['password'];
      _governmentIdError = fieldErrors['governmentIdText'];
      _associationIdError = fieldErrors['faIdText'];
    });
  }
}
