import 'package:flutter/material.dart';
import '../services/log_service.dart';
import '../services/user_service.dart';
import '../models/log.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:calendar_date_picker2/calendar_date_picker2.dart';

// Dashboard ekranı stateless widget'ı
class DashboardScreen extends StatefulWidget {
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<List<Log>> logsFuture;
  DateTime? _startDate;
  DateTime? _endDate;
  String _selectedAction = 'Tümü';
  bool _isLoading = false;
  final TextEditingController _searchController = TextEditingController();
  List<Log> _currentLogs = [];

  // İstatistik değişkenleri
  int _totalTaskCompleteCount = 0;
  int _activeUsersCount = 0;
  int _todayCheckInsCount = 0;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('tr_TR', null);
    _fetchLogs();
    _fetchStatistics();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchStatistics() async {
    try {
      // Toplam TaskComplete sayısı için log çağrısı
      final allLogs = await LogService.getLogs(action: 'TaskComplete');
      setState(() {
        _totalTaskCompleteCount = allLogs.length;
      });

      // Aktif kullanıcı sayısı için users çağrısı
      final users = await UserService.getUsers();
      setState(() {
        _activeUsersCount = users.length;
      });

      // Bugünkü CheckIn sayısı için log çağrısı
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      
      final todayLogs = await LogService.getLogs(
        startDateUtc: startOfDay,
        endDateUtc: endOfDay,
        action: 'CheckIn',
      );
      setState(() {
        _todayCheckInsCount = todayLogs.length;
      });
    } catch (e) {
      print('İstatistik verileri alınırken hata: $e');
    }
  }

  void _fetchLogs() {
    setState(() {
      logsFuture = LogService.getLogs(
        startDateUtc: _startDate,
        endDateUtc: _endDate,
        action: _selectedAction == 'Tümü' ? null : _selectedAction,
      ).then((logs) {
        _currentLogs = logs;
        return _filterLogs(logs, _searchController.text);
      });
    });
  }

  List<Log> _filterLogs(List<Log> logs, String query) {
    if (query.isEmpty) return logs;
    
    final lowercaseQuery = query.toLowerCase();
    return logs.where((log) => 
      log.userName.toLowerCase().contains(lowercaseQuery)
    ).toList();
  }

  void _onSearchChanged(String query) {
    setState(() {
      logsFuture = Future.value(_filterLogs(_currentLogs, query));
    });
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final Size screenSize = MediaQuery.of(context).size;
    final double dialogWidth = screenSize.width * 0.4;
    final double dialogHeight = screenSize.height * 0.6;

    final List<DateTime?>? picked = await showDialog<List<DateTime?>>(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            width: dialogWidth,
            height: dialogHeight,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Color(0xFF4F46E5),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Tarih Aralığı Seçin',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: CalendarDatePicker2(
                    config: CalendarDatePicker2Config(
                      calendarType: CalendarDatePicker2Type.range,
                      selectedDayHighlightColor: const Color(0xFF4F46E5),
                      weekdayLabels: ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'],
                      weekdayLabelTextStyle: const TextStyle(
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w600,
                      ),
                      controlsTextStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                      dayTextStyle: const TextStyle(
                        color: Color(0xFF1E293B),
                        fontWeight: FontWeight.w500,
                      ),
                      selectedDayTextStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      currentDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    ),
                    value: _startDate != null && _endDate != null ? [_startDate!, _endDate!] : [],
                    onValueChanged: (dates) {
                      if (dates.length == 2 && dates[0] != null && dates[1] != null) {
                        Navigator.of(context).pop(dates);
                      }
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: Color(0xFFE2E8F0),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text(
                          'İptal',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          final dates = context.findAncestorStateOfType<State<CalendarDatePicker2>>()?.widget.value;
                          if (dates != null && dates.length == 2 && dates[0] != null && dates[1] != null) {
                            Navigator.of(context).pop(dates);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4F46E5),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Uygula',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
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
      },
    );

    if (picked != null && picked.length == 2 && picked[0] != null && picked[1] != null) {
      setState(() {
        _startDate = picked[0]!;
        _endDate = picked[1]!;
      });
      _fetchLogs();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF8FAFC),
            Color(0xFFF1F5F9),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.dashboard_rounded,
                  size: 32,
                  color: Color(0xFF4F46E5),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Gösterge Paneli',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const Spacer(),
                _buildRefreshButton(),
              ],
            ),
            const SizedBox(height: 24),
            _buildStatisticsCards(),
            const SizedBox(height: 24),
            _buildFiltersCard(),
            const SizedBox(height: 24),
            Expanded(
              child: _buildLogsCard(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRefreshButton() {
    return ElevatedButton.icon(
      onPressed: () {
        _fetchLogs();
        _fetchStatistics();
      },
      icon: const Icon(Icons.refresh_rounded),
      label: const Text('Yenile'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF4F46E5),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 0,
      ),
    );
  }

  Widget _buildStatisticsCards() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            title: 'Toplam Kontrol',
            value: _totalTaskCompleteCount.toString(),
            icon: Icons.check_circle_rounded,
            color: const Color(0xFF10B981),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            title: 'Aktif Kullanıcılar',
            value: _activeUsersCount.toString(),
            icon: Icons.people_rounded,
            color: const Color(0xFF4F46E5),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            title: 'Bugünkü Kontroller',
            value: _todayCheckInsCount.toString(),
            icon: Icons.today_rounded,
            color: const Color(0xFFF59E0B),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 10,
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
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.trending_up_rounded,
                color: color,
                size: 20,
              ),
              const SizedBox(width: 4),
              Text(
                '+15%',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.filter_list_rounded,
                  color: Color(0xFF4F46E5),
                  size: 24,
                ),
                SizedBox(width: 12),
                Text(
                  'Filtreler',
                  style: TextStyle(
                    fontSize: 18,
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
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'İsme göre ara...',
                        prefixIcon: Icon(Icons.search, color: Color(0xFF64748B)),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      onChanged: _onSearchChanged,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDateRange(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              _startDate != null && _endDate != null
                                  ? '${DateFormat('dd.MM.yyyy', 'tr_TR').format(_startDate!)} - ${DateFormat('dd.MM.yyyy', 'tr_TR').format(_endDate!)}'
                                  : 'Tarih Seçin',
                              style: TextStyle(
                                color: _startDate != null ? const Color(0xFF1E293B) : const Color(0xFF64748B),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 20,
                            color: Color(0xFF64748B),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButtonFormField<String>(
                        value: _selectedAction,
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(horizontal: 16),
                          border: InputBorder.none,
                        ),
                        items: ['Tümü', 'Login', 'TaskComplete', 'CheckIn']
                            .map((action) => DropdownMenuItem(
                                  value: action,
                                  child: Text(action),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedAction = value;
                            });
                            _fetchLogs();
                          }
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    LogService.downloadLogsExcel(
                      startDateUtc: _startDate,
                      endDateUtc: _endDate,
                      action: _selectedAction,
                    );
                  },
                  icon: const Icon(Icons.download_rounded),
                  label: const Text('Excel İndir'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4F46E5),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
    );
  }

  Widget _buildLogsCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: Colors.white,
      child: FutureBuilder<List<Log>>(
        future: logsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF4F46E5),
              ),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 48,
                    color: Color(0xFFEF4444),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Hata: ${snapshot.error}',
                    style: const TextStyle(
                      color: Color(0xFFEF4444),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          }
          final logs = snapshot.data!;
          return Padding(
            padding: const EdgeInsets.all(4),
            child: DataTable2(
              columnSpacing: 24,
              horizontalMargin: 24,
              headingRowHeight: 48,
              dataRowHeight: 56,
              headingTextStyle: const TextStyle(
                color: Color(0xFF1E293B),
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              dataTextStyle: const TextStyle(
                color: Color(0xFF334155),
                fontSize: 14,
              ),
              headingRowColor: MaterialStateProperty.all(const Color(0xFFF8FAFC)),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
              ),
              columns: const [
                DataColumn2(
                  label: Text('Tarih'),
                  size: ColumnSize.M,
                ),
                DataColumn2(
                  label: Text('Kullanıcı'),
                  size: ColumnSize.L,
                ),
                DataColumn2(
                  label: Text('Aksiyon'),
                  size: ColumnSize.M,
                ),
                DataColumn2(
                  label: Text('Açıklama'),
                  size: ColumnSize.L,
                ),
              ],
              rows: logs.map((log) {
                return DataRow2(
                  cells: [
                    DataCell(Text(
                      DateFormat('dd.MM.yyyy HH:mm', 'tr_TR').format(DateTime.parse(log.timestamp)),
                    )),
                    DataCell(Text(log.userName)),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _getActionColor(log.action).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getActionIcon(log.action),
                              size: 16,
                              color: _getActionColor(log.action),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              log.action,
                              style: TextStyle(
                                color: _getActionColor(log.action),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    DataCell(Text(log.description)),
                  ],
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }

  Color _getActionColor(String action) {
    switch (action) {
      case 'Login':
        return const Color(0xFF4F46E5);
      case 'TaskComplete':
        return const Color(0xFF10B981);
      case 'CheckIn':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF64748B);
    }
  }

  IconData _getActionIcon(String action) {
    switch (action) {
      case 'Login':
        return Icons.login_rounded;
      case 'TaskComplete':
        return Icons.check_circle_rounded;
      case 'CheckIn':
        return Icons.location_on_rounded;
      default:
        return Icons.info_rounded;
    }
  }
}