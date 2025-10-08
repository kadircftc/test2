import 'package:flutter/material.dart';
import 'package:data_table_2/data_table_2.dart';
import '../models/building.dart';
import '../services/building_service.dart';
import '../services/user_service.dart';
import '../models/user.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../models/faculty.dart';
import '../services/faculty_service.dart';
import '../models/campus.dart';
import '../services/campus_service.dart';
import '../models/floor.dart';
import '../services/floor_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../models/control_point_models.dart';
import '../services/control_point_service.dart';
// Diğer servis ve modelleri de ekleyebilirsin

class ControlScreen extends StatefulWidget {
  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<Tab> tabs = [
    const Tab(text: 'Kullanıcılar'),
    const Tab(text: 'Yerleşkeler'),
    const Tab(text: 'Fakülteler'),
    const Tab(text: 'Binalar'),
    const Tab(text: 'Katlar'),
    const Tab(text: 'Kontrol Noktaları'),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: tabs.length, vsync: this);
    initializeDateFormatting('tr_TR', null);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kontrol Paneli',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4F46E5),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 2,
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TabBar(
              controller: _tabController,
              tabs: tabs,
              labelColor: const Color(0xFF4F46E5),
              unselectedLabelColor: Colors.grey,
              indicatorColor: const Color(0xFF4F46E5),
              indicatorWeight: 3,
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                UsersTab(),
                CampusTab(),
                FacultyTab(),
                BuildingsTab(),
                FloorsTab(),
                ControlPointsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BuildingsTab extends StatefulWidget {
  @override
  State<BuildingsTab> createState() => _BuildingsTabState();
}

class _BuildingsTabState extends State<BuildingsTab> {
  List<Building> _buildings = [];
  List<Building> _filteredBuildings = [];
  List<Campus> _campuses = [];
  List<Faculty> _faculties = [];
  bool _isLoading = false;
  bool isSubmitting = false;
  final TextEditingController _searchController = TextEditingController();

  // Seçili ID'ler
  int? _selectedCampusId;
  int? _selectedFacultyId;

  @override
  void initState() {
    super.initState();
    _loadCampuses();
  }

  Future<void> _loadCampuses() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final campuses = await CampusService.getCampuses();
      if (!mounted) return;
      setState(() {
        _campuses = campuses;
        _isLoading = false;
      });
      if (_campuses.isNotEmpty) {
        _selectedCampusId = _campuses.first.id;
        _loadFaculties(_selectedCampusId!);
      }
    } catch (e) {
      print('Error loading campuses: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Yerleşke listesi yüklenirken hata oluştu: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadFaculties(int campusId) async {
    setState(() => _isLoading = true);
    try {
      final faculties = await FacultyService.getFacultiesByCampus(campusId);
      setState(() {
        _faculties = faculties;
        _selectedFacultyId = null;
        _buildings = [];
        _filteredBuildings = [];
        _isLoading = false;
      });
      if (_faculties.isNotEmpty) {
        _selectedFacultyId = _faculties.first.id;
        _loadBuildings(_selectedFacultyId!);
      }
    } catch (e) {
      print('Error loading faculties: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fakülte listesi yüklenirken hata oluştu: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadBuildings(int facultyId) async {
    setState(() => _isLoading = true);
    try {
      final buildings = await BuildingService.getBuildingsByFaculty(facultyId);
      setState(() {
        _buildings = buildings;
        _filteredBuildings = buildings;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading buildings: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Bina listesi yüklenirken hata oluştu: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _filterBuildings(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredBuildings = _buildings;
      } else {
        _filteredBuildings = _buildings
            .where((building) =>
                building.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.grey[100]!,
            Colors.white,
          ],
        ),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Bina Yönetimi',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4F46E5),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.05),
                                spreadRadius: 1,
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: DropdownButtonFormField<int>(
                            dropdownColor: Colors.white,
                            decoration: InputDecoration(
                              labelText: 'Kampüs',
                              labelStyle: TextStyle(color: Colors.grey[600]),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    const BorderSide(color: Color(0xFF4F46E5)),
                              ),
                            ),
                            value: _selectedCampusId,
                            items: _campuses.map((campus) {
                              return DropdownMenuItem<int>(
                                value: campus.id,
                                child: Text(campus.name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedCampusId = value;
                                  _selectedFacultyId = null;
                                  _faculties = [];
                                  _buildings = [];
                                  _filteredBuildings = [];
                                });
                                _loadFaculties(value);
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.05),
                                spreadRadius: 1,
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: DropdownButtonFormField<int>(
                            dropdownColor: Colors.white,
                            decoration: InputDecoration(
                              labelText: 'Fakülte',
                              labelStyle: TextStyle(color: Colors.grey[600]),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    const BorderSide(color: Color(0xFF4F46E5)),
                              ),
                            ),
                            value: _selectedFacultyId,
                            items: _faculties.map((faculty) {
                              return DropdownMenuItem<int>(
                                value: faculty.id,
                                child: Text(faculty.name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedFacultyId = value;
                                  _buildings = [];
                                  _filteredBuildings = [];
                                });
                                _loadBuildings(value);
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.05),
                                spreadRadius: 1,
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              labelText: 'Bina Ara...',
                              labelStyle: TextStyle(color: Colors.grey[600]),
                              prefixIcon:
                                  Icon(Icons.search, color: Colors.grey[400]),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    const BorderSide(color: Color(0xFF4F46E5)),
                              ),
                            ),
                            onChanged: _filterBuildings,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4F46E5),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 20,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        icon: const Icon(Icons.add),
                        label: const Text(
                          'Yeni Bina',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onPressed: _selectedFacultyId == null
                            ? null
                            : () => _showAddBuildingDialog(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF4F46E5),
                    ),
                  )
                : Container(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          spreadRadius: 1,
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: _filteredBuildings.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.business,
                                  size: 64,
                                  color: Colors.grey[300],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _searchController.text.isEmpty
                                      ? 'Henüz bina eklenmemiş'
                                      : 'Arama sonucu bulunamadı',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: _filteredBuildings.length,
                              separatorBuilder: (context, index) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final building = _filteredBuildings[index];
                                return Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    leading: Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF4F46E5)
                                            .withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.business,
                                        color: Color(0xFF4F46E5),
                                      ),
                                    ),
                                    title: Text(
                                      building.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'Oluşturulma: ${building.createdAt}',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 14,
                                      ),
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            color: Color(0xFF4F46E5),
                                          ),
                                          tooltip: 'Düzenle',
                                          onPressed: () =>
                                              _showEditBuildingDialog(
                                                  context, building),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          tooltip: 'Sil',
                                          onPressed: () =>
                                              _showDeleteBuildingDialog(
                                                  context, building),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddBuildingDialog(BuildContext context) async {
    final TextEditingController nameController = TextEditingController();
    int? selectedFacultyId;
    int? selectedCampusId;
    bool isSubmitting = false;
    List<Faculty> faculties = [];
    List<Campus> campuses = [];
    bool isLoadingFaculties = true;
    bool isLoadingCampuses = true;

    try {
      campuses = await CampusService.getCampuses();
      print('Loaded campuses: $campuses');
      isLoadingCampuses = false;
    } catch (e) {
      print('Error loading campuses: $e');
      isLoadingCampuses = false;
    }

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Yeni Bina Ekle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Bina Adı',
                  hintText: 'Örn: A Blok, Kütüphane',
                  errorText: nameController.text.isEmpty
                      ? 'Bina adı boş olamaz'
                      : null,
                  prefixIcon: const Icon(Icons.business),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (isLoadingCampuses)
                const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF4F46E5),
                  ),
                )
              else if (campuses.isEmpty)
                const Text(
                  'Kampüs listesi yüklenemedi',
                  style: TextStyle(color: Colors.red),
                )
              else
                DropdownButtonFormField<int>(
                  dropdownColor: Colors.white,
                  value: selectedCampusId,
                  decoration: InputDecoration(
                    labelText: 'Kampüs',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: [
                    const DropdownMenuItem<int>(
                      value: null,
                      child: Text('Kampüs Seçiniz'),
                    ),
                    ...campuses
                        .map((campus) => DropdownMenuItem<int>(
                              value: campus.id,
                              child: Text(campus.name),
                            ))
                        .toList(),
                  ],
                  onChanged: (value) async {
                    setState(() {
                      selectedCampusId = value;
                      selectedFacultyId = null;
                      isLoadingFaculties = true;
                    });
                    if (value != null) {
                      try {
                        faculties =
                            await FacultyService.getFacultiesByCampus(value);
                        setState(() {
                          isLoadingFaculties = false;
                        });
                      } catch (e) {
                        print('Error loading faculties: $e');
                        setState(() {
                          isLoadingFaculties = false;
                        });
                      }
                    }
                  },
                ),
              const SizedBox(height: 16),
              if (selectedCampusId != null)
                if (isLoadingFaculties)
                  const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF4F46E5),
                    ),
                  )
                else if (faculties.isEmpty)
                  const Text(
                    'Fakülte listesi yüklenemedi',
                    style: TextStyle(color: Colors.red),
                  )
                else
                  DropdownButtonFormField<int>(
                    dropdownColor: Colors.white,
                    value: selectedFacultyId,
                    decoration: InputDecoration(
                      labelText: 'Fakülte',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: [
                      const DropdownMenuItem<int>(
                        value: null,
                        child: Text('Fakülte Seçiniz'),
                      ),
                      ...faculties
                          .map((faculty) => DropdownMenuItem<int>(
                                value: faculty.id,
                                child: Text(faculty.name),
                              ))
                          .toList(),
                    ],
                    onChanged: (value) {
                      setState(() => selectedFacultyId = value);
                    },
                  ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('İptal'),
              onPressed:
                  isSubmitting ? null : () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
              ),
              child: isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Ekle', style: TextStyle(color: Colors.white)),
              onPressed: isSubmitting ||
                      selectedFacultyId == null ||
                      selectedCampusId == null ||
                      nameController.text.isEmpty
                  ? null
                  : () async {
                      await _submitAddBuilding(context, nameController.text,
                          selectedFacultyId!, selectedCampusId!, setState);
                    },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitAddBuilding(BuildContext context, String name,
      int facultyId, int campusId, StateSetter setState) async {
    setState(() => isSubmitting = true);
    try {
      await BuildingService.addBuilding(name, facultyId, campusId);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bina başarıyla eklendi'),
            backgroundColor: Colors.green,
          ),
        );
      }
      _loadBuildings(facultyId);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Bina eklenirken hata oluştu: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  Future<void> _showEditBuildingDialog(
      BuildContext context, Building building) async {
    final TextEditingController nameController =
        TextEditingController(text: building.name);
    bool isSubmitting = false;

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Bina Düzenle'),
          content: TextFormField(
            controller: nameController,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Bina Adı',
              hintText: 'Örn: A Blok, Kütüphane',
              errorText:
                  nameController.text.isEmpty ? 'Bina adı boş olamaz' : null,
              prefixIcon: const Icon(Icons.business),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) async {
              if (nameController.text.isNotEmpty) {
                await _submitEditBuilding(
                    context, building.id, nameController.text, setState);
              }
            },
          ),
          actions: [
            TextButton(
              child: const Text('İptal'),
              onPressed:
                  isSubmitting ? null : () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
              ),
              child: isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Kaydet', style: TextStyle(color: Colors.white)),
              onPressed: isSubmitting
                  ? null
                  : () async {
                      if (nameController.text.isNotEmpty) {
                        await _submitEditBuilding(context, building.id,
                            nameController.text, setState);
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitEditBuilding(BuildContext context, int buildingId,
      String name, StateSetter setState) async {
    setState(() => isSubmitting = true);
    try {
      await BuildingService.updateBuilding(buildingId, name);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bina başarıyla güncellendi'),
            backgroundColor: Colors.green,
          ),
        );
      }
      _loadBuildings(_selectedFacultyId!);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Bina güncellenirken hata oluştu: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  Future<void> _showDeleteBuildingDialog(
      BuildContext context, Building building) {
    bool isSubmitting = false;

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Binayı Sil'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Bu binayı silmek istediğinizden emin misiniz?'),
              const SizedBox(height: 8),
              Text(
                'Bina: ${building.name}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Bu işlem geri alınamaz ve binaya bağlı tüm verileri silecektir.',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('İptal'),
              onPressed:
                  isSubmitting ? null : () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Sil', style: TextStyle(color: Colors.white)),
              onPressed: isSubmitting
                  ? null
                  : () async {
                      setState(() => isSubmitting = true);
                      try {
                        await BuildingService.deleteBuilding(building.id);
                        if (mounted) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Bina başarıyla silindi'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          _loadBuildings(_selectedFacultyId!);
                        }
                      } catch (e) {
                        if (mounted) {
                          String errorMessage = e.toString();
                          if (errorMessage.contains('404')) {
                            errorMessage =
                                'Bina bulunamadı. Sayfayı yenileyip tekrar deneyiniz.';
                            _loadBuildings(_selectedFacultyId!);
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(errorMessage),
                              backgroundColor: Colors.red,
                              action: SnackBarAction(
                                label: 'Yenile',
                                textColor: Colors.white,
                                onPressed: () =>
                                    _loadBuildings(_selectedFacultyId!),
                              ),
                            ),
                          );
                          Navigator.of(context).pop();
                        }
                      } finally {
                        if (mounted) {
                          setState(() => isSubmitting = false);
                        }
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }
}

class UsersTab extends StatefulWidget {
  @override
  State<UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends State<UsersTab> {
  List<User> _users = [];
  List<User> _filteredUsers = [];
  bool _isLoading = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    try {
      final users = await UserService.getUsers();
      setState(() {
        _users = users;
        _filteredUsers = users;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e')),
      );
    }
  }

  void _filterUsers(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredUsers = _users;
      } else {
        _filteredUsers = _users
            .where((user) =>
                user.firstName.toLowerCase().contains(query.toLowerCase()) ||
                user.lastName.toLowerCase().contains(query.toLowerCase()) ||
                user.username.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.grey[100]!,
            Colors.white,
          ],
        ),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kullanıcı Yönetimi',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4F46E5),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.05),
                                spreadRadius: 1,
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Ad, Soyad veya E-posta ile ara...',
                              prefixIcon:
                                  Icon(Icons.search, color: Colors.grey[400]),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                    color: Color(0xFF4F46E5), width: 2),
                              ),
                              filled: true,
                              fillColor: Colors.grey[50],
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                            ),
                            onChanged: _filterUsers,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4F46E5),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 20,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        icon: const Icon(Icons.add),
                        label: const Text(
                          'Yeni Kullanıcı',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onPressed: () => _showAddUserDialog(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF4F46E5),
                      ),
                    )
                  : _filteredUsers.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.people,
                                size: 64,
                                color: Colors.grey[300],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _searchController.text.isEmpty
                                    ? 'Henüz kullanıcı eklenmemiş'
                                    : 'Arama sonucu bulunamadı',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: DataTable2(
                            headingRowColor: MaterialStateProperty.all(
                              const Color(0xFF4F46E5).withOpacity(0.1),
                            ),
                            columnSpacing: 24,
                            horizontalMargin: 24,
                            headingRowHeight: 60,
                            dataRowHeight: 72,
                            columns: const [
                              DataColumn2(
                                label: Text(
                                  'Ad Soyad',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF4F46E5),
                                  ),
                                ),
                                size: ColumnSize.L,
                              ),
                              DataColumn2(
                                label: Text(
                                  'E-posta',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF4F46E5),
                                  ),
                                ),
                                size: ColumnSize.L,
                              ),
                              DataColumn2(
                                label: Text(
                                  'Rol',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF4F46E5),
                                  ),
                                ),
                                size: ColumnSize.S,
                              ),
                              DataColumn2(
                                label: Text(
                                  'İşlemler',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF4F46E5),
                                  ),
                                ),
                                size: ColumnSize.S,
                              ),
                            ],
                            rows: _filteredUsers.map((user) {
                              return DataRow(
                                cells: [
                                  DataCell(
                                    Row(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF4F46E5)
                                                .withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: const Icon(
                                            Icons.person,
                                            color: Color(0xFF4F46E5),
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          '${user.firstName} ${user.lastName}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      user.username,
                                      style: TextStyle(
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: user.role == 'Admin'
                                            ? const Color(0xFF4F46E5)
                                                .withOpacity(0.1)
                                            : Colors.green.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        user.role == 'Admin'
                                            ? 'Yönetici'
                                            : 'Güvenlik',
                                        style: TextStyle(
                                          color: user.role == 'Admin'
                                              ? const Color(0xFF4F46E5)
                                              : Colors.green,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            color: Color(0xFF4F46E5),
                                          ),
                                          tooltip: 'Düzenle',
                                          onPressed: () => _showEditUserDialog(
                                              context, user),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddUserDialog(BuildContext context) async {
    final TextEditingController firstNameController = TextEditingController();
    final TextEditingController lastNameController = TextEditingController();
    final TextEditingController usernameController = TextEditingController();
    String selectedRole = 'SecurityPersonnel';
    bool isStudent = false;

    return showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Yeni Kullanıcı Ekle'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: firstNameController,
                  decoration: const InputDecoration(
                    labelText: 'Ad',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: lastNameController,
                  decoration: const InputDecoration(
                    labelText: 'Soyad',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: usernameController,
                  decoration: const InputDecoration(
                    labelText: 'E-posta',
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  dropdownColor: Colors.white,
                  value: selectedRole,
                  decoration: const InputDecoration(
                    labelText: 'Rol',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'SecurityPersonnel',
                      child: Text('Güvenlik Personeli'),
                    ),
                    DropdownMenuItem(
                      value: 'Admin',
                      child: Text('Yönetici'),
                    ),
                  ],
                  onChanged: (String? value) {
                    if (value != null) {
                      setState(() => selectedRole = value);
                    }
                  },
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  title: const Text('Öğrenci'),
                  value: isStudent,
                  onChanged: (bool? value) {
                    if (value != null) {
                      setState(() => isStudent = value);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('İptal'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
              ),
              child: const Text(
                'Ekle',
                style: TextStyle(color: Colors.white),
              ),
              onPressed: () async {
                if (firstNameController.text.isNotEmpty &&
                    lastNameController.text.isNotEmpty &&
                    usernameController.text.isNotEmpty) {
                  try {
                    await UserService.addUser({
                      'firstName': firstNameController.text,
                      'lastName': lastNameController.text,
                      'username': usernameController.text,
                      'role': selectedRole,
                      'isStudent': isStudent,
                    });
                    Navigator.of(context).pop();
                    _loadUsers();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Kullanıcı başarıyla eklendi')),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Hata: $e')),
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditUserDialog(BuildContext context, User user) async {
    final TextEditingController firstNameController =
        TextEditingController(text: user.firstName);
    final TextEditingController lastNameController =
        TextEditingController(text: user.lastName);
    final TextEditingController usernameController =
        TextEditingController(text: user.username);
    String selectedRole = user.role;
    bool isStudent = user.isStudent;

    return showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Kullanıcı Düzenle'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: firstNameController,
                  decoration: const InputDecoration(
                    labelText: 'Ad',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: lastNameController,
                  decoration: const InputDecoration(
                    labelText: 'Soyad',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: usernameController,
                  decoration: const InputDecoration(
                    labelText: 'E-posta',
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  dropdownColor: Colors.white,
                  value: selectedRole,
                  decoration: const InputDecoration(
                    labelText: 'Rol',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'SecurityPersonnel',
                      child: Text('Güvenlik Personeli'),
                    ),
                    DropdownMenuItem(
                      value: 'Admin',
                      child: Text('Yönetici'),
                    ),
                  ],
                  onChanged: (String? value) {
                    if (value != null) {
                      setState(() => selectedRole = value);
                    }
                  },
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  title: const Text('Öğrenci'),
                  value: isStudent,
                  onChanged: (bool? value) {
                    if (value != null) {
                      setState(() => isStudent = value);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('İptal'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
              ),
              child: const Text('Kaydet'),
              onPressed: () async {
                if (firstNameController.text.isNotEmpty &&
                    lastNameController.text.isNotEmpty &&
                    usernameController.text.isNotEmpty) {
                  try {
                    await UserService.updateUser(user.id, {
                      'firstName': firstNameController.text,
                      'lastName': lastNameController.text,
                      'username': usernameController.text,
                      'role': selectedRole,
                      'isStudent': isStudent,
                    });
                    Navigator.of(context).pop();
                    _loadUsers();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Kullanıcı başarıyla güncellendi')),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Hata: $e')),
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class FloorsTab extends StatefulWidget {
  @override
  State<FloorsTab> createState() => _FloorsTabState();
}

class _FloorsTabState extends State<FloorsTab> {
  List<Floor> _floors = [];
  List<Floor> _filteredFloors = [];
  bool _isLoading = false;
  final TextEditingController _searchController = TextEditingController();

  // Filtreleme için gerekli listeler
  List<Campus> _campuses = [];
  List<Faculty> _faculties = [];
  List<Building> _buildings = [];

  // Seçili ID'ler
  int? _selectedCampusId;
  int? _selectedFacultyId;
  int? _selectedBuildingId;

  @override
  void initState() {
    super.initState();
    _loadCampuses();
  }

  Future<void> _loadCampuses() async {
    setState(() => _isLoading = true);
    try {
      final campuses = await CampusService.getCampuses();
      setState(() {
        _campuses = campuses;
        _isLoading = false;
      });
      if (_campuses.isNotEmpty) {
        _selectedCampusId = _campuses.first.id;
        _loadFaculties(_selectedCampusId!);
      }
    } catch (e) {
      print('Error loading campuses: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Kampüs listesi yüklenirken hata oluştu: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadFaculties(int campusId) async {
    setState(() => _isLoading = true);
    try {
      final faculties = await FacultyService.getFacultiesByCampus(campusId);
      setState(() {
        _faculties = faculties;
        _selectedFacultyId = null;
        _selectedBuildingId = null;
        _buildings = [];
        _floors = [];
        _filteredFloors = [];
        _isLoading = false;
      });
      if (_faculties.isNotEmpty) {
        _selectedFacultyId = _faculties.first.id;
        _loadBuildings(_selectedFacultyId!);
      }
    } catch (e) {
      print('Error loading faculties: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fakülte listesi yüklenirken hata oluştu: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadBuildings(int facultyId) async {
    setState(() => _isLoading = true);
    try {
      final buildings = await BuildingService.getBuildingsByFaculty(facultyId);
      setState(() {
        _buildings = buildings;
        _selectedBuildingId = null;
        _floors = [];
        _filteredFloors = [];
        _isLoading = false;
      });
      if (_buildings.isNotEmpty) {
        _selectedBuildingId = _buildings.first.id;
        _loadFloors();
      }
    } catch (e) {
      print('Error loading buildings: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Bina listesi yüklenirken hata oluştu: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadFloors() async {
    if (_selectedBuildingId == null) return;

    setState(() => _isLoading = true);
    try {
      print('Loading floors for building ID: $_selectedBuildingId');
      final floors =
          await FloorService.getFloorsByBuilding(_selectedBuildingId!);
      print('Loaded floors: $floors');

      if (mounted) {
        setState(() {
          _floors = floors;
          _filteredFloors = floors;
          _isLoading = false;
        });
        print('Updated floors list: $_floors');
      }
    } catch (e) {
      print('Error loading floors: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kat listesi yüklenirken hata oluştu: $e')),
        );
      }
    }
  }

  void _filterFloors(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredFloors = _floors;
      } else {
        _filteredFloors = _floors
            .where((floor) =>
                floor.name.toLowerCase().contains(query.toLowerCase()) ||
                floor.level.toString().contains(query))
            .toList();
      }
    });
  }

  Future<void> _showAddFloorDialog(BuildContext context) async {
    int? level;
    bool isSubmitting = false;

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Yeni Kat Ekle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Seçili Bina: ${_buildings.firstWhere((b) => b.id == _selectedBuildingId).name}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Kat Numarası',
                  hintText: 'Örn: 1, 2, -1',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  setState(() => level = int.tryParse(value));
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('İptal'),
              onPressed:
                  isSubmitting ? null : () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
              ),
              child: isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Ekle', style: TextStyle(color: Colors.white)),
              onPressed: isSubmitting || level == null
                  ? null
                  : () async {
                      setState(() => isSubmitting = true);
                      try {
                        await FloorService.addFloor(
                            level!, _selectedBuildingId!);
                        if (mounted) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Kat başarıyla eklendi'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                        _loadFloors();
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Kat eklenirken hata oluştu: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      } finally {
                        if (mounted) {
                          setState(() => isSubmitting = false);
                        }
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditFloorDialog(BuildContext context, Floor floor) async {
    int? selectedBuildingId = floor.buildingId;
    int? level = floor.level;
    bool isSubmitting = false;
    List<Building> buildings = [];
    bool isLoadingBuildings = true;

    try {
      buildings = await BuildingService.getBuildings();
      print('Loaded buildings: $buildings');
      isLoadingBuildings = false;
    } catch (e) {
      print('Error loading buildings: $e');
      isLoadingBuildings = false;
    }

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Kat Düzenle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isLoadingBuildings)
                const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF4F46E5),
                  ),
                )
              else if (buildings.isEmpty)
                const Text(
                  'Bina listesi yüklenemedi',
                  style: TextStyle(color: Colors.red),
                )
              else
                DropdownButtonFormField<int>(
                  dropdownColor: Colors.white,
                  value: selectedBuildingId,
                  decoration: InputDecoration(
                    labelText: 'Bina',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: [
                    const DropdownMenuItem<int>(
                      value: null,
                      child: Text('Bina Seçiniz'),
                    ),
                    ...buildings
                        .map((building) => DropdownMenuItem<int>(
                              value: building.id,
                              child: Text(building.name),
                            ))
                        .toList(),
                  ],
                  onChanged: (value) {
                    setState(() => selectedBuildingId = value);
                  },
                ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: floor.level.toString(),
                decoration: InputDecoration(
                  labelText: 'Kat Numarası',
                  hintText: 'Örn: 1, 2, -1',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  setState(() => level = int.tryParse(value));
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('İptal'),
              onPressed:
                  isSubmitting ? null : () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
              ),
              child: isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Kaydet', style: TextStyle(color: Colors.white)),
              onPressed: isSubmitting ||
                      selectedBuildingId == null ||
                      level == null
                  ? null
                  : () async {
                      setState(() => isSubmitting = true);
                      try {
                        await FloorService.updateFloor(
                            floor.id, level!, selectedBuildingId!);
                        if (mounted) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Kat başarıyla güncellendi'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                        _loadFloors();
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  Text('Kat güncellenirken hata oluştu: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      } finally {
                        if (mounted) {
                          setState(() => isSubmitting = false);
                        }
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDeleteFloorDialog(BuildContext context, Floor floor) {
    bool isSubmitting = false;

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Katı Sil'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Bu katı silmek istediğinizden emin misiniz?'),
              const SizedBox(height: 8),
              Text(
                'Kat: ${floor.name}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Bu işlem geri alınamaz ve kata bağlı tüm verileri silecektir.',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('İptal'),
              onPressed:
                  isSubmitting ? null : () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Sil', style: TextStyle(color: Colors.white)),
              onPressed: isSubmitting
                  ? null
                  : () async {
                      setState(() => isSubmitting = true);
                      try {
                        await FloorService.deleteFloor(floor.id);
                        if (mounted) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Kat başarıyla silindi'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          _loadFloors();
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Kat silinirken hata oluştu: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          Navigator.of(context).pop();
                        }
                      } finally {
                        if (mounted) {
                          setState(() => isSubmitting = false);
                        }
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.grey[100]!,
            Colors.white,
          ],
        ),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kat Yönetimi',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4F46E5),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.05),
                                spreadRadius: 1,
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: DropdownButtonFormField<int>(
                            dropdownColor: Colors.white,
                            value: _selectedCampusId,
                            decoration: InputDecoration(
                              labelText: 'Kampüs',
                              labelStyle: TextStyle(color: Colors.grey[600]),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    const BorderSide(color: Color(0xFF4F46E5)),
                              ),
                            ),
                            items: _campuses.map((campus) {
                              return DropdownMenuItem<int>(
                                value: campus.id,
                                child: Text(campus.name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedCampusId = value;
                                  _selectedFacultyId = null;
                                  _faculties = [];
                                  _buildings = [];
                                  _floors = [];
                                  _filteredFloors = [];
                                });
                                _loadFaculties(value);
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.05),
                                spreadRadius: 1,
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: DropdownButtonFormField<int>(
                            dropdownColor: Colors.white,
                            value: _selectedFacultyId,
                            decoration: InputDecoration(
                              labelText: 'Fakülte',
                              labelStyle: TextStyle(color: Colors.grey[600]),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    const BorderSide(color: Color(0xFF4F46E5)),
                              ),
                            ),
                            items: _faculties.map((faculty) {
                              return DropdownMenuItem<int>(
                                value: faculty.id,
                                child: Text(faculty.name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedFacultyId = value;
                                  _selectedBuildingId = null;
                                  _buildings = [];
                                  _floors = [];
                                  _filteredFloors = [];
                                });
                                _loadBuildings(value);
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.05),
                                spreadRadius: 1,
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: DropdownButtonFormField<int>(
                            dropdownColor: Colors.white,
                            value: _selectedBuildingId,
                            decoration: InputDecoration(
                              labelText: 'Bina',
                              labelStyle: TextStyle(color: Colors.grey[600]),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    const BorderSide(color: Color(0xFF4F46E5)),
                              ),
                            ),
                            items: _buildings.map((building) {
                              return DropdownMenuItem<int>(
                                value: building.id,
                                child: Text(building.name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedBuildingId = value;
                                });
                                _loadFloors();
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.05),
                                spreadRadius: 1,
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              labelText: 'Kat Ara...',
                              labelStyle: TextStyle(color: Colors.grey[600]),
                              prefixIcon:
                                  Icon(Icons.search, color: Colors.grey[400]),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    const BorderSide(color: Color(0xFF4F46E5)),
                              ),
                            ),
                            onChanged: _filterFloors,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4F46E5),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 20,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        icon: const Icon(Icons.add),
                        label: const Text(
                          'Yeni Kat',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onPressed: _selectedBuildingId == null
                            ? null
                            : () => _showAddFloorDialog(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF4F46E5),
                      ),
                    )
                  : _filteredFloors.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.layers,
                                size: 64,
                                color: Colors.grey[300],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _searchController.text.isEmpty
                                    ? 'Henüz kat eklenmemiş'
                                    : 'Arama sonucu bulunamadı',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: DataTable2(
                            headingRowColor: MaterialStateProperty.all(
                              const Color(0xFF4F46E5).withOpacity(0.1),
                            ),
                            columnSpacing: 24,
                            horizontalMargin: 24,
                            headingRowHeight: 60,
                            dataRowHeight: 72,
                            columns: const [
                              DataColumn2(
                                label: Text(
                                  'Kat Numarası',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF4F46E5),
                                  ),
                                ),
                                size: ColumnSize.S,
                              ),
                              DataColumn2(
                                label: Text(
                                  'Bina',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF4F46E5),
                                  ),
                                ),
                                size: ColumnSize.L,
                              ),
                              DataColumn2(
                                label: Text(
                                  'İşlemler',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF4F46E5),
                                  ),
                                ),
                                size: ColumnSize.S,
                              ),
                            ],
                            rows: _filteredFloors.map((floor) {
                              return DataRow(
                                cells: [
                                  DataCell(
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF4F46E5)
                                            .withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        floor.level.toString(),
                                        style: const TextStyle(
                                          color: Color(0xFF4F46E5),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Row(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF4F46E5)
                                                .withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: const Icon(
                                            Icons.business,
                                            color: Color(0xFF4F46E5),
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          floor.buildingName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  DataCell(
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            color: Color(0xFF4F46E5),
                                          ),
                                          tooltip: 'Düzenle',
                                          onPressed: () => _showEditFloorDialog(
                                              context, floor),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          tooltip: 'Sil',
                                          onPressed: () =>
                                              _showDeleteFloorDialog(
                                                  context, floor),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
            ),
          ),
        ],
      ),
    );
  }
}

class ControlPointsTab extends StatefulWidget {
  @override
  State<ControlPointsTab> createState() => _ControlPointsTabState();
}

class _ControlPointsTabState extends State<ControlPointsTab> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _labelController = TextEditingController();
  final TextEditingController _qrIdController = TextEditingController();
  final TextEditingController _nfcUidController = TextEditingController();
  final TextEditingController _latitudeController = TextEditingController();
  final TextEditingController _longitudeController = TextEditingController();

  List<ControlPointCampus> _campuses = [];
  List<ControlPointFaculty> _faculties = [];
  List<ControlPointBuilding> _buildings = [];
  List<ControlPointFloor> _floors = [];
  List<ControlPoint> _controlPoints = [];
  List<ControlPoint> _filteredControlPoints = [];

  int? _selectedCampusId;
  int? _selectedFacultyId;
  int? _selectedBuildingId;
  int? _selectedFloorId;

  bool _isLoading = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadCampuses();
  }

  Future<void> _loadControlPoints(int floorId) async {
    setState(() {
      _isLoading = true;
      _controlPoints = [];
      _filteredControlPoints = [];
    });

    try {
      print('Loading control points for floor ID: $floorId');
      final points = await ControlPointService.getControlPointsByFloor(floorId);

      if (mounted) {
        setState(() {
          _controlPoints = points;
          _filteredControlPoints = _filterControlPoints(points, _searchQuery);
          _isLoading = false;
        });
        print('Loaded ${points.length} control points');
      }
    } catch (e) {
      print('Error loading control points: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Kontrol noktaları yüklenirken hata oluştu: $e')),
        );
      }
    }
  }

  List<ControlPoint> _filterControlPoints(
      List<ControlPoint> points, String query) {
    if (query.isEmpty) return points;

    final lowercaseQuery = query.toLowerCase();
    return points.where((point) {
      return point.label.toLowerCase().contains(lowercaseQuery) ||
          point.qrUid.toLowerCase().contains(lowercaseQuery) ||
          point.nfcUid.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      _filteredControlPoints = _filterControlPoints(_controlPoints, query);
    });
  }

  void _loadCampuses() async {
    setState(() => _isLoading = true);
    try {
      final campuses = await ControlPointService.getCampuses();
      setState(() {
        _campuses = campuses;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Yerleşke listesi yüklenirken hata oluştu: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadFaculties(int campusId) async {
    setState(() {
      _isLoading = true;
      _selectedFacultyId = null;
      _selectedBuildingId = null;
      _selectedFloorId = null;
      _faculties = [];
      _buildings = [];
      _floors = [];
      _controlPoints = [];
      _filteredControlPoints = [];
    });

    try {
      final faculties =
          await ControlPointService.getFacultiesByCampus(campusId);
      setState(() {
        _faculties = faculties;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fakülte listesi yüklenirken hata oluştu: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadBuildings(int facultyId) async {
    setState(() {
      _isLoading = true;
      _selectedBuildingId = null;
      _selectedFloorId = null;
      _buildings = [];
      _floors = [];
      _controlPoints = [];
      _filteredControlPoints = [];
    });

    try {
      final buildings =
          await ControlPointService.getBuildingsByFaculty(facultyId);
      setState(() {
        _buildings = buildings;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Bina listesi yüklenirken hata oluştu: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadFloors(int buildingId) async {
    setState(() {
      _isLoading = true;
      _selectedFloorId = null;
      _floors = [];
      _controlPoints = [];
      _filteredControlPoints = [];
    });

    try {
      print('Loading floors for building ID: $buildingId');
      final floors = await ControlPointService.getFloorsByBuilding(buildingId);
      print('Loaded floors: $floors');

      if (mounted) {
        setState(() {
          _floors = floors;
          _isLoading = false;
        });
        print('Updated floors list: $_floors');
      }
    } catch (e) {
      print('Error loading floors: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kat listesi yüklenirken hata oluştu: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFF8FAFC),
            const Color(0xFFF1F5F9),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  spreadRadius: 0,
                ),
              ],
            ),
            margin: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4F46E5).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: Color(0xFF4F46E5),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'Kontrol Noktaları',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: _selectedFloorId == null
                          ? null
                          : () => _showAddDialog(),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Yeni Kontrol Noktası'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4F46E5),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: DropdownButtonFormField<int>(
                          value: _selectedCampusId,
                          decoration: InputDecoration(
                            hintText: 'Yerleşke Seçin',
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          items: _campuses.map((campus) {
                            return DropdownMenuItem<int>(
                              value: campus.id,
                              child: Text(campus.name),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _selectedCampusId = value;
                                _selectedFacultyId = null;
                                _selectedBuildingId = null;
                                _selectedFloorId = null;
                                _faculties = [];
                                _buildings = [];
                                _floors = [];
                                _controlPoints = [];
                                _filteredControlPoints = [];
                              });
                              _loadFaculties(value);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: DropdownButtonFormField<int>(
                          value: _selectedFacultyId,
                          decoration: InputDecoration(
                            hintText: 'Fakülte Seçin',
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          items: _faculties.map((faculty) {
                            return DropdownMenuItem<int>(
                              value: faculty.id,
                              child: Text(faculty.name),
                            );
                          }).toList(),
                          onChanged: _selectedCampusId == null
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setState(() {
                                      _selectedFacultyId = value;
                                      _selectedBuildingId = null;
                                      _selectedFloorId = null;
                                      _buildings = [];
                                      _floors = [];
                                      _controlPoints = [];
                                      _filteredControlPoints = [];
                                    });
                                    _loadBuildings(value);
                                  }
                                },
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: DropdownButtonFormField<int>(
                          value: _selectedBuildingId,
                          decoration: InputDecoration(
                            hintText: 'Bina Seçin',
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          items: _buildings.map((building) {
                            return DropdownMenuItem<int>(
                              value: building.id,
                              child: Text(building.name),
                            );
                          }).toList(),
                          onChanged: _selectedFacultyId == null
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setState(() {
                                      _selectedBuildingId = value;
                                      _selectedFloorId = null;
                                      _floors = [];
                                      _controlPoints = [];
                                      _filteredControlPoints = [];
                                    });
                                    _loadFloors(value);
                                  }
                                },
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: DropdownButtonFormField<int>(
                          value: _selectedFloorId,
                          decoration: InputDecoration(
                            hintText: 'Kat Seçin',
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          items: _floors.map((floor) {
                            return DropdownMenuItem<int>(
                              value: floor.id,
                              child: Text(floor.name),
                            );
                          }).toList(),
                          onChanged: _selectedBuildingId == null
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setState(() {
                                      _selectedFloorId = value;
                                      _controlPoints = [];
                                      _filteredControlPoints = [];
                                    });
                                    _loadControlPoints(value);
                                  }
                                },
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Kontrol noktası ara...',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: Color(0xFF64748B),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF4F46E5),
                      ),
                    )
                  : _filteredControlPoints.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.location_off_rounded,
                                size: 64,
                                color: const Color(0xFFCBD5E1),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _searchController.text.isEmpty
                                    ? 'Henüz kontrol noktası eklenmemiş'
                                    : 'Arama sonucu bulunamadı',
                                style: TextStyle(
                                  color: const Color(0xFF64748B),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: ListView.separated(
                            padding: const EdgeInsets.all(24),
                            itemCount: _filteredControlPoints.length,
                            separatorBuilder: (context, index) => const Divider(
                              height: 1,
                              color: Color(0xFFE2E8F0),
                            ),
                            itemBuilder: (context, index) {
                              final point = _filteredControlPoints[index];
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                  horizontal: 24,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF4F46E5)
                                            .withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.location_on_rounded,
                                        color: Color(0xFF4F46E5),
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            point.label,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF1E293B),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFF4F46E5)
                                                      .withOpacity(0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    const Icon(
                                                      Icons.qr_code_rounded,
                                                      size: 16,
                                                      color: Color(0xFF4F46E5),
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      point.qrUid,
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        color:
                                                            Color(0xFF4F46E5),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFF4F46E5)
                                                      .withOpacity(0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    const Icon(
                                                      Icons.nfc_rounded,
                                                      size: 16,
                                                      color: Color(0xFF4F46E5),
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      point.nfcUid,
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        color:
                                                            Color(0xFF4F46E5),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (point.latitude != 0 &&
                                              point.longitude != 0) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              'Konum: ${point.latitude}, ${point.longitude}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: const Color(0xFF64748B),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit_rounded,
                                            color: Color(0xFF4F46E5),
                                          ),
                                          onPressed: () =>
                                              _showEditControlPointDialog(
                                                  point),
                                          tooltip: 'Düzenle',
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_rounded,
                                            color: Color(0xFFEF4444),
                                          ),
                                          onPressed: () =>
                                              _deleteControlPoint(point.id),
                                          tooltip: 'Sil',
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required int? value,
    required List<DropdownMenuItem<int>> items,
    required void Function(int?)? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonFormField<int>(
        dropdownColor: Colors.white,
        value: value,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[600]),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF4F46E5)),
          ),
        ),
        items: items,
        onChanged: onChanged,
      ),
    );
  }

  Future<void> _addControlPoint() async {
    try {
      final authService = AuthService();
      final token = await authService.getToken();
      final headers = {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      final url = Uri.parse('${ApiService.baseUrl}/admin/control-points');
      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode({
          'label': _labelController.text,
          'qrUid': _qrIdController.text,
          'nfcUid': _nfcUidController.text,
          'latitude': _latitudeController.text,
          'longitude': _longitudeController.text,
          'floorId': _selectedFloorId,
        }),
      );

      if (response.statusCode == 201) {
        if (_selectedFloorId != null) {
          _loadControlPoints(_selectedFloorId!);
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kontrol noktası başarıyla eklendi')),
        );
      } else {
        throw Exception(
            'Kontrol noktası eklenemedi! Status: ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e')),
      );
    }
  }

  Future<void> _deleteControlPoint(int id) async {
    try {
      final authService = AuthService();
      final token = await authService.getToken();
      final headers = {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      final url = Uri.parse('${ApiService.baseUrl}/admin/control-points/$id');
      final response = await http.delete(url, headers: headers);

      if (response.statusCode == 200 || response.statusCode == 204) {
        if (_selectedFloorId != null) {
          _loadControlPoints(_selectedFloorId!);
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kontrol noktası başarıyla silindi')),
        );
      } else {
        throw Exception(
            'Kontrol noktası silinemedi! Status: ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e')),
      );
    }
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Yeni Kontrol Noktası',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _labelController,
                decoration: InputDecoration(
                  labelText: 'Etiket',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF4F46E5)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _qrIdController,
                decoration: InputDecoration(
                  labelText: 'QR ID',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF4F46E5)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nfcUidController,
                decoration: InputDecoration(
                  labelText: 'NFC UID',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF4F46E5)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _latitudeController,
                decoration: InputDecoration(
                  labelText: 'Latitude',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF4F46E5)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _longitudeController,
                decoration: InputDecoration(
                  labelText: 'Longitude',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF4F46E5)),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'İptal',
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      _addControlPoint();
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4F46E5),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: const Text('Ekle'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditControlPointDialog(ControlPoint point) {
    final TextEditingController labelController =
        TextEditingController(text: point.label);
    final TextEditingController qrUidController =
        TextEditingController(text: point.qrUid);
    final TextEditingController nfcUidController =
        TextEditingController(text: point.nfcUid);
    final TextEditingController latitudeController =
        TextEditingController(text: point.latitude.toString());
    final TextEditingController longitudeController =
        TextEditingController(text: point.longitude.toString());
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Kontrol Noktası Düzenle'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: labelController,
                  decoration: InputDecoration(
                    labelText: 'Etiket',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: qrUidController,
                  decoration: InputDecoration(
                    labelText: 'QR UID',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nfcUidController,
                  decoration: InputDecoration(
                    labelText: 'NFC UID',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: latitudeController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Enlem',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: longitudeController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Boylam',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('İptal'),
              onPressed:
                  isSubmitting ? null : () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
              ),
              child: isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Kaydet', style: TextStyle(color: Colors.white)),
              onPressed: isSubmitting
                  ? null
                  : () async {
                      setState(() => isSubmitting = true);
                      try {
                        final latitude =
                            double.tryParse(latitudeController.text) ?? 0;
                        final longitude =
                            double.tryParse(longitudeController.text) ?? 0;

                        await ControlPointService.updateControlPoint(
                          point.id,
                          label: labelController.text,
                          qrUid: qrUidController.text,
                          nfcUid: nfcUidController.text,
                          latitude: latitude,
                          longitude: longitude,
                        );

                        if (mounted) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('Kontrol noktası başarıyla güncellendi'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          if (_selectedFloorId != null) {
                            _loadControlPoints(_selectedFloorId!);
                          }
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Kontrol noktası güncellenirken hata oluştu: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      } finally {
                        if (mounted) {
                          setState(() => isSubmitting = false);
                        }
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }

  // ... rest of the code ...
}

class CampusTab extends StatefulWidget {
  @override
  State<CampusTab> createState() => _CampusTabState();
}

class _CampusTabState extends State<CampusTab> {
  List<Campus> _campuses = [];
  List<Campus> _filteredCampuses = [];
  bool _isLoading = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCampuses();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCampuses() async {
    setState(() => _isLoading = true);
    try {
      final campuses = await CampusService.getCampuses();
      setState(() {
        _campuses = campuses;
        _filteredCampuses = campuses;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading campuses: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Yerleşke listesi yüklenirken hata oluştu: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _filterCampuses(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredCampuses = _campuses;
      } else {
        _filteredCampuses = _campuses
            .where((campus) =>
                campus.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFF8FAFC),
            const Color(0xFFF1F5F9),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  spreadRadius: 0,
                ),
              ],
            ),
            margin: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4F46E5).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.location_city_rounded,
                        color: Color(0xFF4F46E5),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'Yerleşke Yönetimi',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Yerleşke Ara...',
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: const Color(0xFF64748B),
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          onChanged: _filterCampuses,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: () => _showAddCampusDialog(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Yeni Yerleşke'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4F46E5),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF4F46E5),
                    ),
                  )
                : _filteredCampuses.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.location_city_rounded,
                              size: 64,
                              color: const Color(0xFFCBD5E1),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _searchController.text.isEmpty
                                  ? 'Henüz yerleşke eklenmemiş'
                                  : 'Arama sonucu bulunamadı',
                              style: TextStyle(
                                color: const Color(0xFF64748B),
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Container(
                        margin: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              spreadRadius: 0,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: ListView.separated(
                            padding: const EdgeInsets.all(24),
                            itemCount: _filteredCampuses.length,
                            separatorBuilder: (context, index) => const Divider(
                              height: 1,
                              color: Color(0xFFE2E8F0),
                            ),
                            itemBuilder: (context, index) {
                              final campus = _filteredCampuses[index];
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                  horizontal: 24,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF4F46E5)
                                            .withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.location_on_rounded,
                                        color: Color(0xFF4F46E5),
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            campus.name,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF1E293B),
                                            ),
                                          ),
                                          if (campus.address != null &&
                                              campus.address!.isNotEmpty)
                                            Text(
                                              campus.address!,
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: const Color(0xFF64748B),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit_rounded,
                                            color: Color(0xFF4F46E5),
                                          ),
                                          onPressed: () =>
                                              _showEditCampusDialog(
                                                  context, campus),
                                          tooltip: 'Düzenle',
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_rounded,
                                            color: Color(0xFFEF4444),
                                          ),
                                          onPressed: () =>
                                              _showDeleteCampusDialog(
                                                  context, campus),
                                          tooltip: 'Sil',
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddCampusDialog(BuildContext context) async {
    final TextEditingController nameController = TextEditingController();
    bool isSubmitting = false;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Yeni Yerleşke Ekle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Yerleşke Adı',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('İptal'),
              onPressed:
                  isSubmitting ? null : () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Ekle'),
              onPressed: isSubmitting
                  ? null
                  : () async {
                      if (nameController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Yerleşke adı boş olamaz!'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      setState(() => isSubmitting = true);
                      try {
                        await CampusService.addCampus(
                          name: nameController.text,
                        );

                        if (mounted) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Yerleşke başarıyla eklendi'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          _loadCampuses();
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  Text('Yerleşke eklenirken hata oluştu: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      } finally {
                        if (mounted) {
                          setState(() => isSubmitting = false);
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditCampusDialog(
      BuildContext context, Campus campus) async {
    final TextEditingController nameController =
        TextEditingController(text: campus.name);
    bool isSubmitting = false;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Yerleşke Düzenle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Yerleşke Adı',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('İptal'),
              onPressed:
                  isSubmitting ? null : () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Kaydet'),
              onPressed: isSubmitting
                  ? null
                  : () async {
                      if (nameController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Yerleşke adı boş olamaz!'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      setState(() => isSubmitting = true);
                      try {
                        await CampusService.updateCampus(
                          id: campus.id,
                          name: nameController.text,
                        );

                        if (mounted) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Yerleşke başarıyla güncellendi'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          _loadCampuses();
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Yerleşke güncellenirken hata oluştu: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      } finally {
                        if (mounted) {
                          setState(() => isSubmitting = false);
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDeleteCampusDialog(
      BuildContext context, Campus campus) async {
    bool isSubmitting = false;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Yerleşke Sil'),
          content: Text(
              '${campus.name} yerleşkesini silmek istediğinize emin misiniz?'),
          actions: [
            TextButton(
              child: const Text('İptal'),
              onPressed:
                  isSubmitting ? null : () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Sil'),
              onPressed: isSubmitting
                  ? null
                  : () async {
                      setState(() => isSubmitting = true);
                      try {
                        await CampusService.deleteCampus(campus.id);

                        if (mounted) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Yerleşke başarıyla silindi'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          _loadCampuses();
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  Text('Yerleşke silinirken hata oluştu: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      } finally {
                        if (mounted) {
                          setState(() => isSubmitting = false);
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FacultyTab extends StatefulWidget {
  @override
  State<FacultyTab> createState() => _FacultyTabState();
}

class _FacultyTabState extends State<FacultyTab> {
  List<Faculty> _faculties = [];
  List<Faculty> _filteredFaculties = [];
  List<Campus> _campuses = [];
  bool _isLoading = false;
  final TextEditingController _searchController = TextEditingController();
  int? _selectedCampusId;

  @override
  void initState() {
    super.initState();
    _loadCampuses();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCampuses() async {
    setState(() => _isLoading = true);
    try {
      final campuses = await CampusService.getCampuses();
      setState(() {
        _campuses = campuses;
        _isLoading = false;
      });
      if (_campuses.isNotEmpty) {
        _selectedCampusId = _campuses.first.id;
        _loadFaculties(_selectedCampusId!);
      }
    } catch (e) {
      print('Error loading campuses: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Yerleşke listesi yüklenirken hata oluştu: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadFaculties(int campusId) async {
    setState(() => _isLoading = true);
    try {
      final faculties = await FacultyService.getFacultiesByCampus(campusId);
      setState(() {
        _faculties = faculties;
        _filteredFaculties = faculties;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading faculties: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fakülte listesi yüklenirken hata oluştu: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _filterFaculties(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredFaculties = _faculties;
      } else {
        _filteredFaculties = _faculties
            .where((faculty) =>
                faculty.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFF8FAFC),
            const Color(0xFFF1F5F9),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  spreadRadius: 0,
                ),
              ],
            ),
            margin: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4F46E5).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        color: Color(0xFF4F46E5),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'Fakülte Yönetimi',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: DropdownButtonFormField<int>(
                          value: _selectedCampusId,
                          decoration: InputDecoration(
                            hintText: 'Yerleşke Seçin',
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          items: _campuses.map((campus) {
                            return DropdownMenuItem<int>(
                              value: campus.id,
                              child: Text(campus.name),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _selectedCampusId = value;
                                _faculties = [];
                                _filteredFaculties = [];
                              });
                              _loadFaculties(value);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Fakülte Ara...',
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: const Color(0xFF64748B),
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          onChanged: _filterFaculties,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: _selectedCampusId == null
                          ? null
                          : () => _showAddFacultyDialog(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Yeni Fakülte'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4F46E5),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF4F46E5),
                    ),
                  )
                : _filteredFaculties.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.school_rounded,
                              size: 64,
                              color: const Color(0xFFCBD5E1),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _searchController.text.isEmpty
                                  ? 'Henüz fakülte eklenmemiş'
                                  : 'Arama sonucu bulunamadı',
                              style: TextStyle(
                                color: const Color(0xFF64748B),
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Container(
                        margin: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              spreadRadius: 0,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: ListView.separated(
                            padding: const EdgeInsets.all(24),
                            itemCount: _filteredFaculties.length,
                            separatorBuilder: (context, index) => const Divider(
                              height: 1,
                              color: Color(0xFFE2E8F0),
                            ),
                            itemBuilder: (context, index) {
                              final faculty = _filteredFaculties[index];
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                  horizontal: 24,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF4F46E5)
                                            .withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.school_rounded,
                                        color: Color(0xFF4F46E5),
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            faculty.name,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF1E293B),
                                            ),
                                          ),
                                          Text(
                                            'Yerleşke: ${faculty.campusName}',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: const Color(0xFF64748B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit_rounded,
                                            color: Color(0xFF4F46E5),
                                          ),
                                          onPressed: () =>
                                              _showEditFacultyDialog(
                                                  context, faculty),
                                          tooltip: 'Düzenle',
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_rounded,
                                            color: Color(0xFFEF4444),
                                          ),
                                          onPressed: () =>
                                              _showDeleteFacultyDialog(
                                                  context, faculty),
                                          tooltip: 'Sil',
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddFacultyDialog(BuildContext context) async {
    final TextEditingController nameController = TextEditingController();
    bool isSubmitting = false;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Yeni Fakülte Ekle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Fakülte Adı',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('İptal'),
              onPressed:
                  isSubmitting ? null : () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Ekle'),
              onPressed: isSubmitting
                  ? null
                  : () async {
                      if (nameController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Fakülte adı boş olamaz!'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      setState(() => isSubmitting = true);
                      try {
                        await FacultyService.addFaculty(
                          name: nameController.text,
                          campusId: _selectedCampusId!,
                        );

                        if (!mounted) return;
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Fakülte başarıyla eklendi'),
                            backgroundColor: Colors.green,
                          ),
                        );
                        _loadFaculties(_selectedCampusId!);
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Fakülte eklenirken hata oluştu: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      } finally {
                        if (mounted) {
                          setState(() => isSubmitting = false);
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditFacultyDialog(
      BuildContext context, Faculty faculty) async {
    final TextEditingController nameController =
        TextEditingController(text: faculty.name);
    bool isSubmitting = false;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Fakülte Düzenle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Fakülte Adı',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('İptal'),
              onPressed:
                  isSubmitting ? null : () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Kaydet'),
              onPressed: isSubmitting
                  ? null
                  : () async {
                      if (nameController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Fakülte adı boş olamaz!'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      setState(() => isSubmitting = true);
                      try {
                        await FacultyService.updateFaculty(
                          id: faculty.id,
                          name: nameController.text,
                          campusId: faculty.campusId,
                        );

                        if (!mounted) return;
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Fakülte başarıyla güncellendi'),
                            backgroundColor: Colors.green,
                          ),
                        );
                        _loadFaculties(_selectedCampusId!);
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                                Text('Fakülte güncellenirken hata oluştu: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      } finally {
                        if (mounted) {
                          setState(() => isSubmitting = false);
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDeleteFacultyDialog(
      BuildContext context, Faculty faculty) async {
    bool isSubmitting = false;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Fakülte Sil'),
          content: Text(
              '${faculty.name} fakültesini silmek istediğinize emin misiniz?'),
          actions: [
            TextButton(
              child: const Text('İptal'),
              onPressed:
                  isSubmitting ? null : () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Sil'),
              onPressed: isSubmitting
                  ? null
                  : () async {
                      setState(() => isSubmitting = true);
                      try {
                        await FacultyService.deleteFaculty(faculty.id);

                        if (!mounted) return;
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Fakülte başarıyla silindi'),
                            backgroundColor: Colors.green,
                          ),
                        );
                        _loadFaculties(_selectedCampusId!);
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Fakülte silinirken hata oluştu: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      } finally {
                        if (mounted) {
                          setState(() => isSubmitting = false);
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
