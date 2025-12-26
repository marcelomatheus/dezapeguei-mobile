import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../shared/utils/validators.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../domain/models/offer_model.dart';
import '../providers/offers_provider.dart';

class EditOfferScreen extends StatefulWidget {
  final String offerId;

  const EditOfferScreen({super.key, required this.offerId});

  @override
  State<EditOfferScreen> createState() => _EditOfferScreenState();
}

class _EditOfferScreenState extends State<EditOfferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _promotionController = TextEditingController();
  String? _selectedCategoryId;
  OfferCondition _selectedCondition = OfferCondition.USED_GOOD;

  final List<String> _existingImageUrls = [];
  final List<File> _newImages = [];

  final List<Map<String, String>> _specifications = [];
  final _specKeyController = TextEditingController();
  final _specValueController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadOffer();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _promotionController.dispose();
    _specKeyController.dispose();
    _specValueController.dispose();
    super.dispose();
  }

  Future<void> _loadOffer() async {
    try {
      final offersProvider = context.read<OffersProvider>();
      final offer = await offersProvider.getOfferById(widget.offerId);
      if (offer == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Oferta não encontrada.')),
          );
          context.pop();
        }
        return;
      }
      _prefillForm(offer);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erro ao carregar oferta: $e')));
        context.pop();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _prefillForm(OfferModel offer) {
    _titleController.text = offer.title;
    _descriptionController.text = offer.description;
    _priceController.text = offer.price.toStringAsFixed(2);
    _promotionController.text = offer.promotion?.toString() ?? '';
    _selectedCategoryId = offer.categoryId;
    _selectedCondition = offer.condition;
    _existingImageUrls
      ..clear()
      ..addAll(offer.imageUrl);
    _specifications
      ..clear()
      ..addAll(
        offer.specifications.map((s) => {'key': s.key, 'value': s.value}),
      );
  }

  Future<void> _pickImages() async {
    final images = await _imagePicker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _newImages.addAll(images.map((x) => File(x.path)));
      });
    }
  }

  void _removeExistingImage(int index) {
    setState(() {
      _existingImageUrls.removeAt(index);
    });
  }

  void _removeNewImage(int index) {
    setState(() {
      _newImages.removeAt(index);
    });
  }

  void _addSpecification() {
    if (_specKeyController.text.isNotEmpty &&
        _specValueController.text.isNotEmpty) {
      setState(() {
        _specifications.add({
          'key': _specKeyController.text,
          'value': _specValueController.text,
        });
        _specKeyController.clear();
        _specValueController.clear();
      });
    }
  }

  void _removeSpecification(int index) {
    setState(() {
      _specifications.removeAt(index);
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Selecione uma categoria')));
      return;
    }
    if (_existingImageUrls.isEmpty && _newImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mantenha pelo menos uma imagem')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final auth = context.read<AuthProvider>();
      if (auth.user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Faça login para editar ofertas')),
        );
        if (mounted) {
          setState(() {
            _isSaving = false;
          });
        }
        return;
      }

      final ok = await context.read<OffersProvider>().updateOffer(
        id: widget.offerId,
        title: _titleController.text,
        description: _descriptionController.text,
        price: double.parse(_priceController.text.replaceAll(',', '.')),
        categoryId: _selectedCategoryId!,
        condition: _selectedCondition,
        existingImageUrls: _existingImageUrls,
        newImages: _newImages,
        promotion: _promotionController.text.isNotEmpty
            ? double.parse(_promotionController.text.replaceAll(',', '.'))
            : null,
        specifications: _specifications,
      );

      if (!mounted) return;

      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Oferta atualizada com sucesso!')),
        );
        context.go('/offers/${widget.offerId}');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro ao atualizar oferta')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro ao salvar: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: LoadingWidget(message: 'Carregando oferta...'),
      );
    }

    if (_isSaving) {
      return const Scaffold(
        body: LoadingWidget(message: 'Salvando alterações...'),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Editar Oferta')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Fotos',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 120,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    InkWell(
                      onTap: _pickImages,
                      child: Container(
                        width: 120,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate, size: 40),
                            SizedBox(height: 8),
                            Text('Adicionar'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ..._existingImageUrls.asMap().entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                entry.value,
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: InkWell(
                                onTap: () => _removeExistingImage(entry.key),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    ..._newImages.asMap().entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                entry.value,
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: InkWell(
                                onTap: () => _removeNewImage(entry.key),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Título *',
                  hintText: 'Ex: iPhone 12 Pro 128GB',
                ),
                validator: Validators.validateTitle,
                maxLength: 120,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descrição *',
                  hintText: 'Descreva seu produto em detalhes',
                ),
                validator: Validators.validateDescription,
                maxLines: 5,
                maxLength: 5000,
              ),
              const SizedBox(height: 16),
              Consumer<CategoryProvider>(
                builder: (context, categoryProvider, child) {
                  return DropdownButtonFormField<String>(
                    value: _selectedCategoryId,
                    decoration: const InputDecoration(labelText: 'Categoria *'),
                    items: categoryProvider.categories.map((category) {
                      return DropdownMenuItem(
                        value: category.id,
                        child: Text(category.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCategoryId = value;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Selecione uma categoria';
                      }
                      return null;
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<OfferCondition>(
                value: _selectedCondition,
                decoration: const InputDecoration(labelText: 'Condição *'),
                items: OfferCondition.values.map((condition) {
                  return DropdownMenuItem(
                    value: condition,
                    child: Text(condition.displayName),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedCondition = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _priceController,
                      decoration: const InputDecoration(
                        labelText: 'Preço (R\$) *',
                        hintText: '0,00',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: Validators.validatePrice,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _promotionController,
                      decoration: const InputDecoration(
                        labelText: 'Desconto (%)',
                        hintText: '0',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Especificações',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _specKeyController,
                      decoration: const InputDecoration(
                        labelText: 'Nome',
                        hintText: 'Ex: Marca',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _specValueController,
                      decoration: const InputDecoration(
                        labelText: 'Valor',
                        hintText: 'Ex: Apple',
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: _addSpecification,
                  ),
                ],
              ),
              if (_specifications.isNotEmpty) ...[
                const SizedBox(height: 8),
                ..._specifications.asMap().entries.map((entry) {
                  return ListTile(
                    title: Text(
                      '${entry.value['key']}: ${entry.value['value']}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _removeSpecification(entry.key),
                    ),
                  );
                }),
              ],
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Salvar alterações'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
