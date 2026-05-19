import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sayyr/services/user_service.dart';
import 'package:sayyr/services/auth_service.dart';
import 'package:sayyr/widgets/button.dart';
import 'package:sayyr/widgets/input_field.dart';
import 'package:sayyr/widgets/secondary_app_bar.dart';
import 'package:sayyr/gen_l10n/app_localizations.dart';
import 'package:sayyr/utils/theme_utils.dart';

class EditProfilePage extends StatefulWidget {
  final String currentUsername;
  final String? currentName;
  final String? currentGender;
  final String? currentProfileImageUrl;

  const EditProfilePage({
    super.key,
    required this.currentUsername,
    this.currentName,
    this.currentGender,
    this.currentProfileImageUrl,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final UserService _userService = UserService();
  final AuthService _authService = AuthService(); // Add AuthService instance
  final _formKey = GlobalKey<FormState>();
  
  // Add constant for maximum file size (5MB)
  static const int _maxFileSize = 5 * 1024 * 1024; // 5MB in bytes
  
  late TextEditingController _nameController;
  late TextEditingController _usernameController;
  String? _selectedGender; // Will be null by default to indicate no selection
  File? _profileImage;
  bool _isLoading = false;
  String? _errorMessage;
  
  // Add variables for real-time username validation
  Timer? _usernameDebounce;
  bool _isCheckingUsername = false;
  bool _usernameExists = false;
  bool _usernameError = false;
  String _originalUsername = ''; // Store original username to avoid self-match
  bool _removeProfileImage = false;

  // Form change tracking variables
  bool _nameChanged = false;
  bool _usernameChanged = false;
  bool _genderChanged = false;
  String _originalName = '';
  String? _originalGender;
  bool _hasFormChanges = false;

  // Add variable for name validation
  bool _nameError = false;
  
  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName ?? '');
    _usernameController = TextEditingController(text: widget.currentUsername);
    _originalUsername = widget.currentUsername; // Store original username
    _originalName = widget.currentName ?? '';
    _originalGender = widget.currentGender;
    
    // FIXED: Properly attach the username listener
    _usernameController.addListener(_onUsernameChanged);
    // Add the name listener directly to detect text input
    _nameController.addListener(_onNameChanged);
    
    // Initialize gender with current value from widget
    _selectedGender = widget.currentGender;
    
    // Initial username check if it's different from original
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_usernameController.text.isNotEmpty && 
          _usernameController.text.toLowerCase() != _originalUsername.toLowerCase()) {
        _checkUsernameAvailability(_usernameController.text);
      }
    });
  }

  @override
  void dispose() {
    // Cancel debounce timer and remove listener
    _usernameDebounce?.cancel();
    _usernameController.removeListener(_onUsernameChanged);
    _nameController.removeListener(_onNameChanged);
    
    _nameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  // Handle username changes - sanitize without lowercase conversion
  void _onUsernameChanged() {
    _sanitizeUsername(); // First sanitize the input
    
    final username = _usernameController.text;
    final bool changed = username.toLowerCase() != _originalUsername.toLowerCase();
    
    if (changed != _usernameChanged) {
      setState(() {
        _usernameChanged = changed;
        _updateFormChangesStatus();
      });
    }
    
    // Clear previous timer if exists
    if (_usernameDebounce?.isActive ?? false) {
      _usernameDebounce!.cancel();
    }
    
    // Skip validation if empty
    if (username.isEmpty) {
      setState(() {
        _isCheckingUsername = false;
        _usernameExists = false;
        _usernameError = false;
      });
      return;
    }
    
    // Skip validation if too short but show format error
    if (username.length < 3) {
      setState(() {
        _isCheckingUsername = false;
        _usernameExists = false;
        _usernameError = true;
      });
      return;
    }
    
    // Check if username is too long
    if (username.length > 15) {
      setState(() {
        _isCheckingUsername = false;
        _usernameExists = false;
        _usernameError = true;
      });
      return;
    }
    
    // Don't validate if unchanged from original (case-insensitive check)
    if (username.toLowerCase() == _originalUsername.toLowerCase()) {
      setState(() {
        _isCheckingUsername = false;
        _usernameExists = false;
        _usernameError = false;
      });
      return;
    }
    
    // Set checking state
    setState(() {
      _isCheckingUsername = true;
      _usernameError = false;
    });
    
    // Set a new timer for debounce
    _usernameDebounce = Timer(Duration(milliseconds: 800), () async {
      _checkUsernameAvailability(username);
    });
  }

  // NEW: Separate method for username availability check for better reusability
  Future<void> _checkUsernameAvailability(String username) async {
    debugPrint('Checking username availability for: $username');
    // Check username existence - convert to lowercase for the check
    bool exists = await _authService.isUsernameExists(username.toLowerCase());
    
    debugPrint('Username "$username" exists: $exists');
    
    if (mounted) {
      setState(() {
        _isCheckingUsername = false;
        _usernameExists = exists;
        _usernameError = exists;
        // Don't set the global error message anymore, we'll display it directly under the field
        if (exists) {
          // _errorMessage = 'اسم المستخدم موجود بالفعل';
        } else {
          // Clear the error message if it was about username existence
          if (_errorMessage == 'اسم المستخدم موجود بالفعل') {
            _errorMessage = null;
          }
        }
      });
    }
  }

  // Sanitize username without lowercase conversion
  void _sanitizeUsername() {
    final text = _usernameController.text;
    // Only allow letters, numbers, and underscores - remove other characters
    final sanitizedText = text.replaceAll(RegExp(r'[^\w]'), '');
    
    // If the text was changed, update while preserving cursor
    if (text != sanitizedText) {
      final selection = _usernameController.selection;
      final offset = selection.baseOffset;
      
      // Count removed characters before cursor to adjust position
      int removedBefore = 0;
      for (int i = 0; i < offset && i < text.length; i++) {
        if (!RegExp(r'[\w]').hasMatch(text[i])) removedBefore++;
      }
      
      _usernameController.text = sanitizedText;
      
      // Restore cursor position, adjusted for removed characters
      if (offset - removedBefore <= sanitizedText.length) {
        _usernameController.selection = TextSelection.fromPosition(
          TextPosition(offset: offset - removedBefore)
        );
      }
    }
  }

  Future<void> _pickImage() async {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text(l10n.photoGallery),
                onTap: () {
                  Navigator.pop(context);
                  _getImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_camera),
                title: Text(l10n.camera),
                onTap: () {
                  Navigator.pop(context);
                  _getImage(ImageSource.camera);
                },
              ),
              // Only show remove option if user has a profile image
              if (widget.currentProfileImageUrl != null && widget.currentProfileImageUrl!.isNotEmpty || _profileImage != null)
                ListTile(
                  leading: Icon(Icons.delete, color: Colors.red),
                  title: Text(l10n.removePhoto, style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    _removeImage();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _getImage(ImageSource source) async {
    try {
      // For iOS, try to directly use the picker without explicit permission check
      // iOS will handle permission requests internally when needed
      if (Platform.isIOS && source == ImageSource.gallery) {
        _pickImageFromSource(source);
        return;
      }
      
      // For Android, determine the correct permission to request based on the source
      Permission permission;
      
      if (source == ImageSource.camera) {
        // Camera permission is the same for all Android versions
        permission = Permission.camera;
      } else {
        // For Android, check Android version to determine which permission to use
        if (Platform.isAndroid) {
          try {
            // Try to check if photos permission exists by requesting it
            // This indirectly tells us if we're on a newer Android that supports granular permissions
            final photosStatus = await Permission.photos.status;
            debugPrint('Photos permission status check: $photosStatus');
            
            if (photosStatus != PermissionStatus.permanentlyDenied) {
              permission = Permission.photos; // Use photos permission for Android 13+
              debugPrint('Using Permission.photos for newer Android versions');
            } else {
              permission = Permission.storage; // Fallback to storage for older Android
              debugPrint('Using Permission.storage for older Android versions');
            }
          } catch (e) {
            // If there's any error, fall back to storage permission
            permission = Permission.storage;
            debugPrint('Error checking permission type: $e, using storage permission');
          }
        } else {
          // Default to storage permission for other platforms
          permission = Permission.storage;
        }
      }
      
      debugPrint('Checking permission status for: ${permission.toString()}');
      
      // Check permission status
      final status = await permission.status;
      debugPrint('Permission status: ${status.toString()}');
      
      if (status.isGranted || status.isLimited) {
        // Permission already granted, proceed with image picking
        _pickImageFromSource(source);
      } else if (status.isDenied || status.isPermanentlyDenied) {
        // Request permission
        debugPrint('Requesting permission for: ${permission.toString()}');
        final result = await permission.request();
        debugPrint('Permission request result: ${result.toString()}');
        
        if (result.isGranted || result.isLimited) {
          _pickImageFromSource(source);
        } else {
          // For Android, try to pick image anyway as a fallback
          // This is needed because some Android devices/versions handle permissions differently
          if (Platform.isAndroid) {
            debugPrint('Permission denied but trying to pick image directly on Android');
            _pickImageFromSource(source);
          } else {
            _showPermissionDeniedMessage(source);
          }
        }
      } else {
        // Fallback - try to pick image anyway, letting the system handle permissions
        debugPrint('Unknown permission status, trying direct access');
        _pickImageFromSource(source);
      }
    } catch (e) {
      debugPrint('Error in permission handling: $e');
      // Fallback - try to pick image directly
      _pickImageFromSource(source);
    }
  }

  Future<void> _pickImageFromSource(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    
    try {
      debugPrint('Attempting to pick image from: $source');
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      if (image != null) {
        // Check file size
        final File file = File(image.path);
        final int fileSize = await file.length();
        
        debugPrint('Selected image size: $fileSize bytes');
        
        if (fileSize > _maxFileSize) {
          if (mounted) {
            _showFileTooLargeMessage(fileSize);
          }
          return;
        }
        
        if (mounted) {
          setState(() {
            _profileImage = file;
            _removeProfileImage = false; // Reset the flag when adding a new image
            _updateFormChangesStatus();
          });
        }
      } else {
        debugPrint('No image selected');
      }
    } catch (e) {
      if (mounted) {
        _showErrorMessage(e.toString());
      }
      debugPrint('Error picking image: $e');
    }
  }
  
  // Add method to show file size error message
  void _showFileTooLargeMessage(int fileSize) {
    final l10n = AppLocalizations.of(context)!;
    final String formattedSize = _formatFileSize(fileSize);
    final String maxSizeFormatted = _formatFileSize(_maxFileSize);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.imageTooLarge(formattedSize, maxSizeFormatted)),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16),
        duration: Duration(seconds: 5),
        action: SnackBarAction(
          label: l10n.ok,
          onPressed: () {},
          textColor: Colors.white,
        ),
      ),
    );
  }
  
  // Add helper method to format file size
  String _formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }

  void _showPermissionDeniedMessage(ImageSource source) {
    if (!mounted) return;
    
    final l10n = AppLocalizations.of(context)!;
    final sourceString = source == ImageSource.gallery ? l10n.photoGallery : l10n.camera;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.permissionDenied(sourceString)),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16),
        action: SnackBarAction(
          label: l10n.settingsAction,
          onPressed: () => openAppSettings(),
          textColor: Colors.white,
        ),
      ),
    );
  }

  void _showErrorMessage(String message) {
    if (!mounted) return;
    
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.errorOccurred(message)),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16),
      ),
    );
  }


  // Add method to handle removing the image
  void _removeImage() {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _profileImage = null;
      _removeProfileImage = true;
      _updateFormChangesStatus();
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.profilePhotoRemoved),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () {
            setState(() {
              _removeProfileImage = false;
            });
          },
          textColor: Colors.white,
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      // IMPROVED: Force check username availability before saving
      if (_usernameChanged && !_isCheckingUsername) {
        await _checkUsernameAvailability(_usernameController.text);
      }
      
      // Check for username availability before submitting
      if (_usernameExists) {
        // Don't set the global error message anymore, the field already shows it
        return;
      }
      
      // Check for username length
      if (_usernameController.text.length > 15) {
        setState(() {
          // _errorMessage = 'يجب أن لا يتجاوز اسم المستخدم ١٥ حرف';
          _usernameError = true;
        });
        return;
      }
      
      if (_usernameController.text.length < 3) {
        setState(() {
          // _errorMessage = 'يجب أن يحتوي اسم المستخدم على 3 أحرف على الأقل';
          _usernameError = true;
        });
        return;
      }
      
      // Check for name length
      if (_nameController.text.length > 30) {
        setState(() {
          // _errorMessage = 'يجب أن لا يتجاوز الإسم ٣٠ حرف';
          _nameError = true;
        });
        return;
      }

      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      try {
        // Update profile in Firebase - this will handle image uploading to Firebase Storage
        final String? profileImageUrl = await _userService.updateProfile(
          username: _usernameController.text.trim().toLowerCase(),
          name: _nameController.text.trim(),
          gender: _selectedGender, // Pass directly as nullable value
          profileImage: _profileImage,
          removePhoto: _removeProfileImage,
        );
        
        if (!mounted) return;
        
        // Return updated values to previous screen with explicit type
        final Map<String, dynamic> result = {
          'name': _nameController.text,
          'username': _usernameController.text,
          'gender': _selectedGender, // Can be null
          'profileImageUpdated': _profileImage != null || _removeProfileImage,
        };
        
        // Include the profileImageUrl in the result if available or null if removed
        if (_removeProfileImage) {
          result['profileImageUrl'] = null;
          result['profileImageRemoved'] = true;
        } else if (profileImageUrl != null) {
          result['profileImageUrl'] = profileImageUrl;
          debugPrint('Profile image URL saved: $profileImageUrl');
        }
        
        Navigator.pop(context, result);
      } catch (e) {
        if (!mounted) return;
        
        setState(() {
          _errorMessage = 'حدث خطأ أثناء حفظ الملف الشخصي: ${e.toString()}';
        });
        
        // Add mounted check before showing the error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_errorMessage!),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  // Function to open the gender selection page
  Future<void> _openGenderSelection() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GenderSelectionPage(currentGender: _selectedGender),
      ),
    );
    
    // Only update the gender if a value was returned (not null)
    // This prevents the gender from being removed when user presses back
    if (result != null && mounted) {
      setState(() {
        _selectedGender = result;
        _genderChanged = _selectedGender != _originalGender;
        _updateFormChangesStatus();
      });
    }
  }

  // Add name change detection
  void _onNameChanged() {
    final name = _nameController.text;
    final bool changed = name != _originalName;
    
    debugPrint('Name changed: $name, Original: $_originalName, HasChanged: $changed');
    
    if (changed != _nameChanged) {
      setState(() {
        _nameChanged = changed;
        _updateFormChangesStatus();
      });
    }
  }

  // Helper method to update form changes status
  void _updateFormChangesStatus() {
    final bool hasChanges = _nameChanged || 
                          _usernameChanged || 
                          _genderChanged || 
                          _profileImage != null || 
                          _removeProfileImage;
                          
    if (_hasFormChanges != hasChanges) {
      setState(() {
        _hasFormChanges = hasChanges; // Fixed syntax error - removed extra parenthesis
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
          return <Widget>[
            SecondaryAppBar(
              title: l10n.editProfile,
            ),
          ];
        },
          body: Form(
            key: _formKey,
            child: ListView(
              padding: EdgeInsets.all(16),
              children: [
                Center(
                  child: Stack(
                    children: [
                      GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Theme.of(context).primaryColor.withAlpha(26),
                          ),
                          child: _removeProfileImage
                            ? Icon(
                                Icons.person,
                                size: 80,
                                color: Theme.of(context).primaryColor,
                              )
                            : _profileImage != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(60),
                                  child: Image.file(
                                    _profileImage!,
                                    width: 120,
                                    height: 120,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : widget.currentProfileImageUrl != null && widget.currentProfileImageUrl!.isNotEmpty
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(60),
                                    child: Image.network(
                                      widget.currentProfileImageUrl!,
                                      width: 120,
                                      height: 120,
                                      fit: BoxFit.cover,
                                      loadingBuilder: (context, child, loadingProgress) {
                                        if (loadingProgress == null) return child;
                                        return Center(
                                          child: CircularProgressIndicator(
                                            value: loadingProgress.expectedTotalBytes != null
                                                ? loadingProgress.cumulativeBytesLoaded / 
                                                  loadingProgress.expectedTotalBytes!
                                                : null,
                                          ),
                                        );
                                      },
                                      errorBuilder: (context, error, stackTrace) {
                                        return Icon(
                                          Icons.person,
                                          size: 80,
                                          color: Theme.of(context).primaryColor,
                                        );
                                      },
                                    ),
                                  )
                                : Icon(
                                    Icons.person,
                                    size: 80,
                                    color: Theme.of(context).primaryColor,
                                  ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Theme.of(context).primaryColor,
                            ),
                            child: Icon(
                              _removeProfileImage ? Icons.add_photo_alternate : Icons.camera_alt,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 32),
                CustomInputField(
                  label: l10n.name,
                  controller: _nameController,
                  prefixIcon: Icons.person_outline,
                  hasError: _nameError,
                  helperText: _nameController.text.length > 30 
                    ? l10n.nameMaxLength
                    : null,
                  helperTextColor: _nameController.text.length > 30
                    ? Colors.red
                    : null,
                  suffixWidget: _nameController.text.length > 30 
                    ? Tooltip(
                        message: l10n.nameTooLong,
                        child: Icon(
                          Icons.error_outline, 
                          color: Colors.red,
                          size: 26,
                        ),
                      )
                    : null,
                ),
                SizedBox(height: 16),
                CustomInputField(
                  label: l10n.username,
                  controller: _usernameController,
                  prefixIcon: Icons.alternate_email,
                  hasError: _usernameError || _usernameExists,
                  suffixWidget: AnimatedSwitcher(
                    duration: Duration(milliseconds: 300),
                    child: _isCheckingUsername 
                      ? Container(
                          key: ValueKey('loading'),
                          padding: EdgeInsets.all(8),
                          height: 36,
                          width: 36,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                          )
                        )
                      : _usernameExists 
                        ? Tooltip(
                            message: l10n.usernameAlreadyExists,
                            child: Icon(
                              Icons.error_outline, 
                              color: Colors.red,
                              size: 26,
                              key: ValueKey('error'),
                            ),
                          )
                        : _usernameController.text.length > 15
                          ? Tooltip(
                              message: l10n.usernameTooLong,
                              child: Icon(
                                Icons.error_outline, 
                                color: Colors.red,
                                size: 26,
                                key: ValueKey('too_long'),
                              ),
                            )
                        : _usernameController.text.length >= 3 && !_isCheckingUsername && !_usernameExists && _usernameController.text != _originalUsername
                          ? Tooltip(
                              message: l10n.usernameAvailable,
                              child: Icon(
                                Icons.check_circle_outline, 
                                color: Colors.green,
                                size: 26,
                                key: ValueKey('success'),
                              ),
                            )
                          : _usernameController.text.isNotEmpty && _usernameController.text.length < 3
                            ? Tooltip(
                                message: l10n.usernameMinLength,
                                child: Icon(
                                  Icons.info_outline, 
                                  color: Colors.orange,
                                  key: ValueKey('warning'),
                                ),
                              )
                            : SizedBox(key: ValueKey('empty')),
                  ),
                  helperText: _usernameExists
                    ? l10n.usernameAlreadyExists
                    : _usernameController.text.isNotEmpty && !RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(_usernameController.text) 
                      ? l10n.onlyEnglishLetters
                      : _usernameController.text.length > 15
                        ? l10n.usernameMaxLength
                      : _usernameController.text.length < 3 && _usernameController.text.isNotEmpty
                        ? l10n.usernameMinLengthValidation
                      : _usernameController.text.isNotEmpty && _usernameController.text.length >= 3 && !_usernameError && !_isCheckingUsername && !_usernameExists && _usernameController.text != _originalUsername
                        ? l10n.usernameAvailable
                        : null,
                  helperTextColor: _usernameExists
                    ? Colors.red
                    : !RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(_usernameController.text) && _usernameController.text.isNotEmpty
                      ? Colors.red
                      : _usernameController.text.length > 15
                        ? Colors.red
                      : _usernameController.text.length >= 3 && !_usernameError && !_isCheckingUsername 
                        ? Colors.green
                        : Colors.orange,
                ),
                SizedBox(height: 24),
                // Gender selection - match input field styling
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: InkWell(
                    onTap: _openGenderSelection,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: ThemeUtils.getCardColor(context),
                        border: Border.all(
                          color: ThemeUtils.getBorderColor(context),
                          width: 1.0,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          SizedBox(width: 12),
                          Expanded(
                            child: Row(
                              children: [
                                Text(
                                  '${l10n.gender}  ',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: ThemeUtils.getSecondaryTextColor(context),
                                  ),
                                ),
                                if (_selectedGender != null)
                                  Row(
                                    children: [
                                      SizedBox(width: 8),
                                      Text(
                                        _getGenderDisplayText(l10n),
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: ThemeUtils.getSecondaryTextColor(context),
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                          // Arrow to indicate navigation
                          Icon(
                            Icons.chevron_right,
                            color: ThemeUtils.getSecondaryTextColor(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  
                SizedBox(height: 40),
                _isLoading
                  ? CustomButton(
                      text: l10n.savingChanges,
                      onPressed: null,
                    )
                  : CustomButton(
                      text: l10n.saveChanges,
                      onPressed: (_usernameExists || !_hasFormChanges || 
                                 _usernameController.text.length < 3 || 
                                 _usernameController.text.length > 15 ||
                                 _nameController.text.length > 30) 
                               ? null 
                               : _saveProfile,
                      isPrimary: true,
                      isGrayedOut: !_hasFormChanges || 
                                  _usernameController.text.length < 3 || 
                                  _usernameController.text.length > 15 ||
                                  _nameController.text.length > 30,
                    ),
              ],
            ),
          ),
        ),
    );
  }
  
  // Helper function to display the gender text
  String _getGenderDisplayText(AppLocalizations l10n) {
    if (_selectedGender == null) {
      return l10n.gender;
    } else if (_selectedGender == 'male') {
      return l10n.male;
    } else if (_selectedGender == 'female') {
      return l10n.female;
    } else if (_selectedGender == 'not_specified') {
      return l10n.preferNotToSay;
    }
    return l10n.genderSelected;
  }
}

// Reimplemented Gender Selection Page with option to remove selection
class GenderSelectionPage extends StatefulWidget {
  final String? currentGender;
  
  const GenderSelectionPage({super.key, this.currentGender});

  @override
  State<GenderSelectionPage> createState() => _GenderSelectionPageState();
}

class _GenderSelectionPageState extends State<GenderSelectionPage> {
  String? _selectedGender;
  
  @override
  void initState() {
    super.initState();
    // Always initialize with the current gender, don't allow it to be null
    // if the user already had a gender selected
    _selectedGender = widget.currentGender;
  }
  
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
          return <Widget>[
            SecondaryAppBar(
              title: l10n.gender,
            ),
          ];
        },
          body: PopScope(
            // Prevent gender from being reset when back button is pressed
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) {
                return;
              }
              // Don't pass any result back when pressing the back button
              Navigator.pop(context, widget.currentGender);
            },
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    l10n.publicProfile,
                    style: TextStyle(
                      fontSize: 16,
                      color: ThemeUtils.getSecondaryTextColor(context),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.all(16),
                    children: [
                      _buildGenderOption('male', l10n.male),
                      SizedBox(height: 8),
                      _buildGenderOption('female', l10n.female),
                      SizedBox(height: 8),
                      _buildGenderOption('not_specified', l10n.preferNotToSay),
                      SizedBox(height: 24),
                      CustomButton(
                        text: l10n.confirm,
                        onPressed: _selectedGender != null 
                            ? () {
                                Navigator.pop(context, _selectedGender);
                              } 
                            : null,
                        isPrimary: true,
                        isGrayedOut: _selectedGender == null,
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
  
  Widget _buildGenderOption(String value, String label) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedGender = value;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color: _selectedGender == value
                ? Theme.of(context).primaryColor
                : ThemeUtils.getBorderColor(context),
          ),
          borderRadius: BorderRadius.circular(12),
          color: _selectedGender == value
              ? Theme.of(context).primaryColor.withAlpha(26)
              : null,
        ),
        child: Row(
          children: [
            Radio<String>(
              value: value,
              groupValue: _selectedGender,
              onChanged: (String? newValue) {
                setState(() {
                  _selectedGender = newValue;
                });
              },
              activeColor: Theme.of(context).primaryColor,
            ),
            SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: _selectedGender == value
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
