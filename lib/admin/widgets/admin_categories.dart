
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

//----------------UPLOAD CATEGORIES ----------------------
class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({super.key});

  @override
  State<AdminCategoriesScreen> createState() =>
      _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends State<AdminCategoriesScreen> {
  static const Color gold = Color(0xFFC6A15B);
  static const Color cream = Color(0xFFF6F3EC);
  static const Color ink = Color(0xFF29271F);
  static const Color muted = Color(0xFF858074);
  static const Color border = Color(0xFFE8E1D3);

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _categories =>
      _firestore.collection('categories');

  bool _saving = false;
  String _search = '';

  final TextEditingController _nameController =
  TextEditingController();

  final TextEditingController _descriptionController =
  TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _makeId(String value) {
    return value
        .toLowerCase()
        .replaceAll('&', ' and ')
        .replaceAll(RegExp(r"[^a-z0-9]+"), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
  }


  void _message(String message, {bool error = false}) {
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        content: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF171717),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: error
                  ? const Color(0xFFE57373)
                  : const Color(0xFFC6A15B),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: error
                      ? Colors.red.withOpacity(0.13)
                      : const Color(0xFFC6A15B).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  error
                      ? Icons.error_outline_rounded
                      : Icons.check_circle_outline_rounded,
                  color: error
                      ? Colors.red.shade300
                      : const Color(0xFFC6A15B),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      error ? 'ACTION FAILED' : 'BASIKA SUCCESS',
                      style: TextStyle(
                        color: error
                            ? Colors.red.shade300
                            : const Color(0xFFC6A15B),
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.auto_awesome,
                color: const Color(0xFFC6A15B).withOpacity(0.8),
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(
      String label,
      String hint,
      IconData icon,
      ) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: gold, size: 19),
      filled: true,
      fillColor: cream,
      labelStyle: const TextStyle(
        color: muted,
        fontSize: 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: gold, width: 1.5),
      ),
    );
  }

  // ADD / EDIT CATEGORY
  Future<void> _showCategoryDialog({
    DocumentSnapshot<Map<String, dynamic>>? existing,
  }) async {
    final bool isEditing = existing != null;
    final Map<String, dynamic> data = existing?.data() ?? {};

    _nameController.text = (data['name'] ?? '').toString();
    _descriptionController.text =
        (data['description'] ?? '').toString();

    // Load previously saved sizes while editing.
    final List<String> selectedSizes = [];

    final oldSizes = data['sizes'];

    if (oldSizes is List) {
      for (final size in oldSizes) {
        final value = size.toString().trim();

        if (value.isNotEmpty &&
            !selectedSizes.any(
                  (item) => item.toLowerCase() == value.toLowerCase(),
            )) {
          selectedSizes.add(value);
        }
      }
    }

    final sizeController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    try {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              void addSize() {
                final value = sizeController.text.trim();

                if (value.isEmpty) return;

                final alreadyExists = selectedSizes.any(
                      (item) =>
                  item.toLowerCase() == value.toLowerCase(),
                );

                if (alreadyExists) {
                  _message('This size is already added.', error: true);
                  return;
                }

                setDialogState(() {
                  selectedSizes.add(value);
                  sizeController.clear();
                });
              }

              return AlertDialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: Text(
                  isEditing ? 'Edit Category' : 'Add New Category',
                  style: const TextStyle(
                    color: ink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                content: SizedBox(
                  width: 430,
                  child: Form(
                    key: formKey,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                            controller: _nameController,
                            decoration: _decoration(
                              'Category Name',
                              "e.g. Men's Kurta",
                              Icons.category_outlined,
                            ),
                            validator: (value) {
                              if (value == null ||
                                  value.trim().isEmpty) {
                                return 'Please enter category name';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 14),

                          TextFormField(
                            controller: _descriptionController,
                            maxLines: 3,
                            decoration: _decoration(
                              'Description',
                              'Optional category description',
                              Icons.notes_outlined,
                            ),
                          ),

                          const SizedBox(height: 22),

                          // SIZE MANAGEMENT
                          const Text(
                            'PRODUCT SIZES',
                            style: TextStyle(
                              color: ink,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.7,
                            ),
                          ),

                          const SizedBox(height: 5),

                          const Text(
                            'Add any sizes you want for this category.',
                            style: TextStyle(
                              color: muted,
                              fontSize: 11,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: sizeController,
                                  textCapitalization:
                                  TextCapitalization.characters,
                                  decoration: InputDecoration(
                                    hintText: 'Enter size e.g. 28, S, XL',
                                    filled: true,
                                    fillColor: cream,
                                    contentPadding:
                                    const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 13,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius:
                                      BorderRadius.circular(11),
                                      borderSide: const BorderSide(
                                        color: border,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius:
                                      BorderRadius.circular(11),
                                      borderSide: const BorderSide(
                                        color: border,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius:
                                      BorderRadius.circular(11),
                                      borderSide: const BorderSide(
                                        color: gold,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                  onSubmitted: (_) => addSize(),
                                ),
                              ),

                              const SizedBox(width: 8),

                              SizedBox(
                                height: 48,
                                child: ElevatedButton(
                                  onPressed: _saving ? null : addSize,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: gold,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(11),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 15,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.add,
                                    size: 21,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: cream,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: border),
                            ),
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'SELECTED SIZES',
                                        style: TextStyle(
                                          color: muted,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${selectedSizes.length} sizes',
                                      style: const TextStyle(
                                        color: gold,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 10),

                                if (selectedSizes.isEmpty)
                                  const Text(
                                    'No sizes added yet.',
                                    style: TextStyle(
                                      color: muted,
                                      fontSize: 12,
                                    ),
                                  )
                                else
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: selectedSizes.map((size) {
                                      return InputChip(
                                        label: Text(
                                          size,
                                          style: const TextStyle(
                                            color: ink,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        deleteIcon: const Icon(
                                          Icons.close,
                                          size: 15,
                                          color: Colors.red,
                                        ),
                                        onDeleted: _saving
                                            ? null
                                            : () {
                                          setDialogState(() {
                                            selectedSizes.remove(size);
                                          });
                                        },
                                        backgroundColor: Colors.white,
                                        side: const BorderSide(
                                          color: border,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.circular(20),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 18),

                          // CATEGORY ID INFORMATION
                          if (!isEditing)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: cream,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: border),
                              ),
                              child:
                              ValueListenableBuilder<
                                  TextEditingValue>(
                                valueListenable: _nameController,
                                builder: (_, value, __) {
                                  final id = _makeId(value.text);

                                  return Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'AUTO CATEGORY ID',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: muted,
                                          letterSpacing: 1,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        id.isEmpty ? 'category_id' : id,
                                        style: const TextStyle(
                                          color: gold,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),

                          if (isEditing)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: cream,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'Category ID: ${existing.id}\n'
                                    'Folder ID: ${data['folderId'] ?? 'Not set'}\n\n'
                                    'These IDs stay unchanged to protect existing products.',
                                style: const TextStyle(
                                  color: muted,
                                  height: 1.6,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                actions: [
                  TextButton(
                    onPressed: _saving
                        ? null
                        : () => Navigator.pop(dialogContext),
                    child: const Text(
                      'CANCEL',
                      style: TextStyle(color: muted),
                    ),
                  ),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _saving
                        ? null
                        : () async {
                      if (!formKey.currentState!.validate()) {
                        return;
                      }

                      final name =
                      _nameController.text.trim();

                      final description =
                      _descriptionController.text.trim();

                      setDialogState(() => _saving = true);

                      try {
                        if (isEditing) {
                          // Update category without changing
                          // categoryId, folderId or idPrefix.
                          await existing.reference.update({
                            'name': name,
                            'description': description,
                            'sizes': List<String>.from(
                              selectedSizes,
                            ),
                            'updatedAt':
                            FieldValue.serverTimestamp(),
                          });
                        } else {
                          final id = _makeId(name);

                          if (id.isEmpty) {
                            throw Exception(
                              'Invalid category name',
                            );
                          }

                          final ref = _categories.doc(id);
                          final duplicate = await ref.get();

                          if (duplicate.exists) {
                            throw Exception(
                              'This category ID already exists.',
                            );
                          }

                          await ref.set({
                            'name': name,
                            'categoryId': id,
                            'folderId': id,
                            'idPrefix': id,
                            'description': description,
                            'sizes': List<String>.from(
                              selectedSizes,
                            ),
                            'isActive': true,
                            'createdAt':
                            FieldValue.serverTimestamp(),
                            'updatedAt':
                            FieldValue.serverTimestamp(),
                          });
                        }

                        if (!mounted) return;

                        setState(() => _saving = false);

                        Navigator.pop(dialogContext);

                        _message(
                          isEditing
                              ? 'Category updated successfully'
                              : 'Category created successfully',
                        );
                      } catch (e) {
                        setDialogState(() => _saving = false);

                        _message(
                          e.toString().replaceFirst(
                            'Exception: ',
                            '',
                          ),
                          error: true,
                        );
                      }
                    },
                    child: _saving
                        ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : Text(
                      isEditing ? 'UPDATE' : 'SAVE CATEGORY',
                    ),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      sizeController.dispose();
    }
  }

  // ACTIVATE / DEACTIVATE CATEGORY
  Future<void> _toggleStatus(
      DocumentSnapshot<Map<String, dynamic>> document,
      ) async {
    final data = document.data() ?? {};

    final bool active = data['isActive'] != false;

    try {
      await document.reference.update({
        'isActive': !active,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      _message(
        active ? 'Category deactivated' : 'Category activated',
      );
    } catch (e) {
      _message(
        'Unable to update category: $e',
        error: true,
      );
    }
  }

  // DELETE CATEGORY
  Future<void> _deleteCategory(
      DocumentSnapshot<Map<String, dynamic>> document,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text('Delete Category?'),
          content: Text(
            'Delete "${document.data()?['name'] ?? document.id}" '
                'from category management?\n\n'
                'Existing products will NOT be deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text('DELETE'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await document.reference.delete();

      _message(
        'Category deleted. Existing products are safe.',
      );
    } catch (e) {
      _message(
        'Delete failed: $e',
        error: true,
      );
    }
  }

  // CATEGORY CARD
  Widget _categoryCard(
      DocumentSnapshot<Map<String, dynamic>> document,
      ) {
    final data = document.data() ?? {};

    final name = (data['name'] ?? document.id).toString();

    final folderId =
    (data['folderId'] ?? 'Not set').toString();

    final active = data['isActive'] != false;

    final rawSizes = data['sizes'];
    final sizes = rawSizes is List
        ? rawSizes.map((e) => e.toString()).toList()
        : <String>[];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: gold.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.category_outlined,
                  color: gold,
                  size: 22,
                ),
              ),
              const Spacer(),
              PopupMenuButton<String>(
                color: Colors.white,
                onSelected: (value) {
                  if (value == 'edit') {
                    _showCategoryDialog(existing: document);
                  } else if (value == 'toggle') {
                    _toggleStatus(document);
                  } else if (value == 'delete') {
                    _deleteCategory(document);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit Category'),
                  ),
                  PopupMenuItem(
                    value: 'toggle',
                    child: Text(
                      active ? 'Deactivate' : 'Activate',
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Delete Category',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
                child: const Icon(
                  Icons.more_vert,
                  color: muted,
                ),
              ),
            ],
          ),

          const SizedBox(height: 17),

          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: ink,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            'ID: ${document.id}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: muted,
              fontSize: 11,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            'Folder: $folderId',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: muted,
              fontSize: 11,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            'Sizes: ${sizes.isEmpty ? 'Not added' : sizes.join(', ')}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: muted,
              fontSize: 10,
            ),
          ),

          const Spacer(),

          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: active
                      ? Colors.green.withOpacity(0.10)
                      : Colors.orange.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  active ? 'ACTIVE' : 'INACTIVE',
                  style: TextStyle(
                    color: active
                        ? Colors.green.shade700
                        : Colors.orange.shade800,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const Spacer(),

              IconButton(
                tooltip: 'Edit category',
                onPressed: () {
                  _showCategoryDialog(existing: document);
                },
                icon: const Icon(
                  Icons.edit_outlined,
                  color: gold,
                  size: 19,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: cream,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Category Management',
                        style: TextStyle(
                          color: ink,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Create and manage your BASIKA product categories',
                        style: TextStyle(
                          color: muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                ElevatedButton.icon(
                  onPressed: () => _showCategoryDialog(),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('ADD CATEGORY'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 17,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            TextField(
              onChanged: (value) {
                setState(() {
                  _search = value.trim().toLowerCase();
                });
              },
              decoration: _decoration(
                'Search category',
                'Search by name or ID',
                Icons.search,
              ),
            ),

            const SizedBox(height: 18),

            Expanded(
              child: StreamBuilder<
                  QuerySnapshot<Map<String, dynamic>>>(
                stream: _categories.snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Unable to load categories:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: gold,
                      ),
                    );
                  }

                  final documents =
                  (snapshot.data?.docs ?? []).where((doc) {
                    final data = doc.data();

                    final name = (data['name'] ?? doc.id)
                        .toString()
                        .toLowerCase();

                    final id = doc.id.toLowerCase();

                    return name.contains(_search) ||
                        id.contains(_search);
                  }).toList();

                  documents.sort((a, b) {
                    final nameA =
                    (a.data()['name'] ?? a.id)
                        .toString()
                        .toLowerCase();

                    final nameB =
                    (b.data()['name'] ?? b.id)
                        .toString()
                        .toLowerCase();

                    return nameA.compareTo(nameB);
                  });

                  if (documents.isEmpty) {
                    return const Center(
                      child: Text(
                        'No categories found. Add your first category.',
                        style: TextStyle(color: muted),
                      ),
                    );
                  }

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;

                      final columns = width >= 1100
                          ? 4
                          : width >= 750
                          ? 3
                          : width >= 480
                          ? 2
                          : 1;

                      return GridView.builder(
                        itemCount: documents.length,
                        gridDelegate:
                        SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 15,
                          mainAxisExtent: 225,
                        ),
                        itemBuilder: (_, index) {
                          return _categoryCard(documents[index]);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
