import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../../../academies/data/models/academy_model.dart';
import '../../../academies/presentation/providers/academy_providers.dart';
import '../providers/business_owner_providers.dart';

class AcademyFormDialog {
  static const List<String> allSports = [
    'Cricket',
    'Football',
    'Badminton',
    'Tennis',
    'Basketball',
    'Volleyball',
    'Swimming',
    'Kabaddi',
    'Kho-Kho',
    'Table Tennis',
    'Squash',
    'Hockey',
    'Chess',
    'Athletics',
    'Martial Arts',
    'Boxing',
  ];

  static const List<String> allFacilities = [
    'Floodlights',
    'Changing Room',
    'Lockers',
    'Drinking Water',
    'Parking',
    'CCTV',
    'Certified Coaches',
    'Medical Room',
    'Pro Equipment',
    'Gym',
  ];

  static const List<(String, String)> presetCoverImages = [
    (
      'Cricket Academy',
      'https://images.unsplash.com/photo-1541534741688-6078c6bfb5c5?auto=format&fit=crop&w=800&q=80'
    ),
    (
      'Football Turf',
      'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?auto=format&fit=crop&w=800&q=80'
    ),
    (
      'Badminton Arena',
      'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?auto=format&fit=crop&w=800&q=80'
    ),
    (
      'Tennis Court',
      'https://images.unsplash.com/photo-1595435934249-5df7ed86e1c0?auto=format&fit=crop&w=800&q=80'
    ),
    (
      'Multi-Sport Arena',
      'https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=800&q=80'
    ),
  ];

  static void show(
    BuildContext context,
    WidgetRef ref, {
    AcademyModel? academy,
  }) {
    final isEdit = academy != null;

    final nameCtrl = TextEditingController(text: isEdit ? academy.name : '');
    final cityCtrl = TextEditingController(text: isEdit ? academy.city : '');
    final addressCtrl =
        TextEditingController(text: isEdit ? academy.address : '');
    final phoneCtrl =
        TextEditingController(text: isEdit ? academy.contactPhone : '');
    final descCtrl =
        TextEditingController(text: isEdit ? academy.description : '');
    final customUrlCtrl = TextEditingController();

    final List<String> academyImages = [];
    if (isEdit) {
      if (academy.coverImage.isNotEmpty &&
          !academyImages.contains(academy.coverImage)) {
        academyImages.add(academy.coverImage);
      }
      for (final img in academy.gallery) {
        final str = img.toString();
        if (str.isNotEmpty && !academyImages.contains(str)) {
          academyImages.add(str);
        }
      }
    }

    final Set<String> selectedSports = isEdit && academy.sports.isNotEmpty
        ? academy.sports.toSet()
        : {'Cricket'};

    final Set<String> selectedFacilities =
        isEdit && academy.facilities.isNotEmpty
            ? academy.facilities
                .map((f) => f['name']?.toString() ?? '')
                .where((n) => n.isNotEmpty)
                .toSet()
            : {'Certified Coaches', 'Drinking Water', 'Parking'};

    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (stCtx, setDlgState) {
          return AlertDialog(
            title: Row(
              children: [
                Icon(
                  isEdit ? Icons.edit_rounded : Icons.domain_add_rounded,
                  color: Colors.purple,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isEdit ? 'Edit Academy Profile' : 'Register New Academy',
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Academy Name *',
                        hintText: 'e.g. Apex Sports Academy',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: cityCtrl,
                      decoration: const InputDecoration(
                        labelText: 'City *',
                        hintText: 'e.g. Mumbai',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: addressCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Address',
                        hintText: 'e.g. Sector 15, Sports Complex',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        hintText: '+91 9876543210',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'Brief about coaching & facilities',
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Photos & Gallery Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Academy Photos & Gallery',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.purple.withAlpha(25),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${academyImages.length} Photos',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.purple,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '1st photo is Cover Photo. You can add multiple photos for your academy gallery.',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),

                    // Buttons: Pick Multiple from Gallery + Camera
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final picker = ImagePicker();
                              final picked = await picker.pickMultiImage();
                              if (picked.isNotEmpty) {
                                setDlgState(() {
                                  for (final f in picked) {
                                    if (!academyImages.contains(f.path)) {
                                      academyImages.add(f.path);
                                    }
                                  }
                                });
                              }
                            },
                            icon: const Icon(
                              Icons.photo_library_rounded,
                              size: 16,
                              color: Colors.purple,
                            ),
                            label: const Text(
                              'Add Gallery Photos',
                              style: TextStyle(fontSize: 11),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.purple),
                              foregroundColor: Colors.purple,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final picker = ImagePicker();
                            final photo = await picker.pickImage(
                              source: ImageSource.camera,
                            );
                            if (photo != null) {
                              setDlgState(() {
                                if (!academyImages.contains(photo.path)) {
                                  academyImages.add(photo.path);
                                }
                              });
                            }
                          },
                          icon: const Icon(
                            Icons.camera_alt_rounded,
                            size: 16,
                            color: Colors.purple,
                          ),
                          label: const Text(
                            'Camera',
                            style: TextStyle(fontSize: 11),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.purple),
                            foregroundColor: Colors.purple,
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // URL Input with Add Button
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: customUrlCtrl,
                            decoration: InputDecoration(
                              isDense: true,
                              hintText: 'Or enter image URL...',
                              hintStyle: const TextStyle(fontSize: 11),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        ElevatedButton(
                          onPressed: () {
                            final url = customUrlCtrl.text.trim();
                            if (url.isNotEmpty &&
                                (url.startsWith('http://') ||
                                    url.startsWith('https://'))) {
                              setDlgState(() {
                                if (!academyImages.contains(url)) {
                                  academyImages.add(url);
                                }
                                customUrlCtrl.clear();
                              });
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Add URL',
                            style: TextStyle(fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Quick presets
                    const Text(
                      'Quick Presets:',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: presetCoverImages.map((preset) {
                          final isAlreadyAdded =
                              academyImages.contains(preset.$2);
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ActionChip(
                              avatar: Icon(
                                isAlreadyAdded
                                    ? Icons.check_circle_rounded
                                    : Icons.add_circle_outline_rounded,
                                size: 14,
                                color: isAlreadyAdded
                                    ? Colors.green
                                    : Colors.purple,
                              ),
                              label: Text(
                                preset.$1,
                                style: const TextStyle(fontSize: 10),
                              ),
                              backgroundColor: isAlreadyAdded
                                  ? Colors.green.withAlpha(20)
                                  : Colors.purple.withAlpha(15),
                              side: BorderSide(
                                color: isAlreadyAdded
                                    ? Colors.green
                                    : Colors.purple.withAlpha(40),
                              ),
                              onPressed: () {
                                setDlgState(() {
                                  if (isAlreadyAdded) {
                                    academyImages.remove(preset.$2);
                                  } else {
                                    academyImages.add(preset.$2);
                                  }
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    // Image Previews Horizontal List
                    if (academyImages.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 84,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (int idx = 0;
                                  idx < academyImages.length;
                                  idx++) ...[
                                if (idx > 0) const SizedBox(width: 8),
                                Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                        width: 80,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: idx == 0
                                                ? Colors.purple
                                                : Colors.grey.shade300,
                                            width: idx == 0 ? 2 : 1,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: academyImages[idx]
                                                .startsWith('http')
                                            ? Image.network(
                                                ImageUrlHelper.normalize(
                                                  academyImages[idx],
                                                ),
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) =>
                                                    const Icon(
                                                  Icons.broken_image,
                                                  size: 24,
                                                  color: Colors.grey,
                                                ),
                                              )
                                            : Image.file(
                                                File(academyImages[idx]),
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) =>
                                                    const Icon(
                                                  Icons.image,
                                                  size: 24,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                      ),
                                    ),
                                    if (idx == 0)
                                      Positioned(
                                        bottom: 4,
                                        left: 4,
                                        right: 4,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 1,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.purple.withAlpha(220),
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: const Text(
                                            'COVER',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 8,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    Positioned(
                                      top: 2,
                                      right: 2,
                                      child: GestureDetector(
                                        onTap: () {
                                          setDlgState(() {
                                            academyImages.removeAt(idx);
                                          });
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(2),
                                          decoration: const BoxDecoration(
                                            color: Colors.black87,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.close,
                                            size: 12,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    const Text(
                      'Select Supported Sports *',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: allSports.map((sport) {
                        final isSelected = selectedSports.contains(sport);
                        return FilterChip(
                          label:
                              Text(context.tr(sport), style: const TextStyle(fontSize: 11)),
                          selected: isSelected,
                          selectedColor: Colors.purple.withAlpha(30),
                          checkmarkColor: Colors.purple,
                          onSelected: (selected) {
                            setDlgState(() {
                              if (selected) {
                                selectedSports.add(sport);
                              } else {
                                if (selectedSports.length > 1) {
                                  selectedSports.remove(sport);
                                }
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Select Facilities & Amenities',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: allFacilities.map((fac) {
                        final isSelected = selectedFacilities.contains(fac);
                        return FilterChip(
                          label:
                              Text(fac, style: const TextStyle(fontSize: 11)),
                          selected: isSelected,
                          selectedColor: Colors.purple.withAlpha(30),
                          checkmarkColor: Colors.purple,
                          onSelected: (selected) {
                            setDlgState(() {
                              if (selected) {
                                selectedFacilities.add(fac);
                              } else {
                                selectedFacilities.remove(fac);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSubmitting ? null : () => Navigator.pop(dialogCtx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: isSubmitting
                    ? null
                    : () async {
                        if (nameCtrl.text.trim().isEmpty ||
                            cityCtrl.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please fill Name and City'),
                            ),
                          );
                          return;
                        }

                        setDlgState(() => isSubmitting = true);

                        // Upload any local device photos to backend
                        final remoteDS =
                            ref.read(academyRemoteDataSourceProvider);
                        final List<String> finalUrls = [];
                        for (final img in academyImages) {
                          if (img.startsWith('http://') ||
                              img.startsWith('https://') ||
                              img.startsWith('/uploads')) {
                            finalUrls.add(img);
                          } else {
                            try {
                              final uploaded = await remoteDS.uploadPhoto(img);
                              if (uploaded.isNotEmpty) {
                                finalUrls.add(uploaded);
                              }
                            } catch (e) {
                              debugPrint('Error uploading academy photo: $e');
                            }
                          }
                        }

                        final data = {
                          'academyName': nameCtrl.text.trim(),
                          'city': cityCtrl.text.trim(),
                          if (addressCtrl.text.trim().isNotEmpty)
                            'address': addressCtrl.text.trim(),
                          if (phoneCtrl.text.trim().isNotEmpty)
                            'phone': phoneCtrl.text.trim(),
                          if (descCtrl.text.trim().isNotEmpty)
                            'description': descCtrl.text.trim(),
                          'coverImage':
                              finalUrls.isNotEmpty ? finalUrls.first : '',
                          'images': finalUrls,
                          'sports': selectedSports.toList(),
                          'facilities': selectedFacilities.toList(),
                          if (!isEdit) ...{
                            'verificationStatus': 'PENDING',
                            'isVerified': false,
                          },
                        };

                        try {
                          if (isEdit) {
                            await ref
                                .read(myAcademiesNotifierProvider.notifier)
                                .updateAcademy(academy.id, data);
                            if (dialogCtx.mounted) {
                              Navigator.pop(dialogCtx);
                            }
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content:
                                      Text('🎉 Academy updated successfully!'),
                                  backgroundColor: Colors.purple,
                                ),
                              );
                            }
                          } else {
                            if (dialogCtx.mounted) {
                              Navigator.pop(dialogCtx);
                            }
                            await ref
                                .read(myAcademiesNotifierProvider.notifier)
                                .createAcademy(data);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    '🎉 Academy registered with photos! Submitted for Admin Verification (PENDING 🟡)',
                                  ),
                                  backgroundColor: Colors.purple,
                                  duration: Duration(seconds: 4),
                                ),
                              );
                            }
                          }
                        } catch (e) {
                          if (dialogCtx.mounted) {
                            setDlgState(() => isSubmitting = false);
                          }
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isEdit
                                      ? 'Failed to update academy: $e'
                                      : 'Failed to register academy: $e',
                                ),
                              ),
                            );
                          }
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                ),
                child: isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(isEdit ? 'Save Changes' : 'Register Academy'),
              ),
            ],
          );
        },
      ),
    );
  }
}
