import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/gempa_model.dart';
import '../providers/gempa_provider.dart';

class GempaPage extends StatefulWidget {
  const GempaPage({super.key});

  @override
  State<GempaPage> createState() => _GempaPageState();
}

class _GempaPageState extends State<GempaPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GempaProvider>().fetchAllData();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _getMagnitudeColor(double mag) {
    if (mag >= 6.0) return Colors.red.shade700;
    if (mag >= 5.0) return Colors.orange.shade800;
    return Colors.teal.shade700;
  }

  String _formatLastUpdated(DateTime? time) {
    if (time == null) return '';
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return 'Diperbarui $hour:$minute';
  }

  void _copyGempaInfo(BuildContext context, GempaModel gempa) {
    final buffer = StringBuffer()
      ..writeln('Info Gempa Bumi BMKG')
      ..writeln('Waktu: ${gempa.tanggal}, ${gempa.jam}')
      ..writeln('Magnitudo: ${gempa.magnitude} SR | Kedalaman: ${gempa.kedalaman}')
      ..writeln('Lokasi: ${gempa.wilayah} (${gempa.lintang}, ${gempa.bujur})');

    if (gempa.potensi != '-') {
      buffer.writeln('Potensi: ${gempa.potensi}');
    }
    if (gempa.dirasakan != '-') {
      buffer.writeln('Dirasakan: ${gempa.dirasakan}');
    }

    Clipboard.setData(ClipboardData(text: buffer.toString().trim()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Informasi gempa berhasil disalin ke clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Info Gempa BMKG',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang Data',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _searchController.clear();
              context.read<GempaProvider>().setSearchQuery('');
              context.read<GempaProvider>().fetchAllData();
            },
          ),
        ],
      ),
      body: Consumer<GempaProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Mengambil data dari server BMKG...'),
                ],
              ),
            );
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.wifi_off, size: 56, color: Colors.red),
                    const SizedBox(height: 12),
                    Text(
                      provider.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: provider.fetchAllData,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.fetchAllData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (provider.autoGempa != null)
                    _buildLatestGempaCard(context, provider.autoGempa!),
                  const SizedBox(height: 20),
                  _buildFilterAndSearch(provider),
                  const SizedBox(height: 10),
                  _buildStatusHeader(provider),
                  const SizedBox(height: 8),
                  _buildGempaList(context, provider),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLatestGempaCard(BuildContext context, GempaModel gempa) {
    final magColor = _getMagnitudeColor(gempa.magnitudeValue);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'GEMPA TERBARU',
                    style: TextStyle(
                      color: Colors.red.shade800,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '${gempa.tanggal} • ${gempa.jam}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: magColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        gempa.magnitude,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'SR / Mag',
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        gempa.wilayah,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Kedalaman: ${gempa.kedalaman} (${gempa.lintang}, ${gempa.bujur})',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.amber.shade300),
              ),
              child: Text(
                gempa.potensi,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.amber.shade900,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                onPressed: () => _showDetailSheet(context, gempa),
                icon: const Icon(Icons.map_outlined, size: 18),
                label: const Text('Lihat Peta Guncangan & Detail'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterAndSearch(GempaProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Dibuat selebar layar agar sejajar dengan kartu dan kotak pencarian
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(
              value: 0,
              icon: Icon(Icons.warning_amber_rounded),
              label: Text('Gempa M ≥ 5.0'),
            ),
            ButtonSegment(
              value: 1,
              icon: Icon(Icons.sensors),
              label: Text('Gempa Dirasakan'),
            ),
          ],
          selected: {provider.selectedTabIndex},
          onSelectionChanged: (selection) {
            provider.setTabIndex(selection.first);
          },
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _searchController,
          onChanged: provider.setSearchQuery,
          decoration: InputDecoration(
            hintText: 'Cari wilayah gempa (misal: Jawa Timur, Maluku)...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: provider.searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      provider.setSearchQuery('');
                    },
                  )
                : null,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusHeader(GempaProvider provider) {
    final count = provider.activeGempaList.length;
    final syncText = _formatLastUpdated(provider.lastUpdated);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Menampilkan $count kejadian gempa',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        if (syncText.isNotEmpty)
          Text(
            syncText,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
      ],
    );
  }

  Widget _buildGempaList(BuildContext context, GempaProvider provider) {
    final list = provider.activeGempaList;
    if (list.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: Text('Data gempa tidak ditemukan.')),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        final magColor = _getMagnitudeColor(item.magnitudeValue);
        final extraInfo = provider.selectedTabIndex == 1 && item.dirasakan != '-'
            ? 'Dirasakan: ${item.dirasakan}'
            : (item.potensi != '-' ? item.potensi : null);

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            leading: CircleAvatar(
              radius: 24,
              backgroundColor: magColor,
              child: Text(
                item.magnitude,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
            title: Text(
              item.wilayah,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.tanggal} ${item.jam} • Kedalaman ${item.kedalaman}',
                    style: const TextStyle(fontSize: 11),
                  ),
                  if (extraInfo != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      extraInfo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showDetailSheet(context, item),
          ),
        );
      },
    );
  }

  void _showDetailSheet(BuildContext context, GempaModel gempa) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          maxChildSize: 0.92,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Detail Informasi Gempa',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          _copyGempaInfo(this.context, gempa);
                        },
                        icon: const Icon(Icons.copy, size: 16),
                        label: const Text('Salin Info'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _detailRow('Waktu Kejadian', '${gempa.tanggal}, ${gempa.jam}'),
                  _detailRow('Magnitudo', '${gempa.magnitude} SR'),
                  _detailRow('Kedalaman', gempa.kedalaman),
                  _detailRow('Koordinat', '${gempa.lintang} - ${gempa.bujur}'),
                  _detailRow('Lokasi Pusat', gempa.wilayah),
                  if (gempa.potensi != '-')
                    _detailRow('Potensi', gempa.potensi),
                  if (gempa.dirasakan != '-')
                    _detailRow('Wilayah Dirasakan', gempa.dirasakan),
                  const SizedBox(height: 16),
                  if (gempa.shakemapUrl.isNotEmpty) ...[
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Peta Guncangan (Shakemap BMKG)',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Cubik/scroll untuk zoom',
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: InteractiveViewer(
                        minScale: 1.0,
                        maxScale: 4.0,
                        child: Image.network(
                          gempa.shakemapUrl,
                          width: double.infinity,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 40),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          },
                          errorBuilder: (_, __, ___) => const Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('Gambar shakemap tidak tersedia.'),
                          ),
                        ),
                      ),
                    ),
                  ] else
                    _buildMmiGuideCard(context),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMmiGuideCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, size: 18),
              SizedBox(width: 8),
              Text(
                'Panduan Skala Intensitas (MMI)',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            '• I - II MMI: Getaran dirasakan oleh beberapa orang, benda ringan bergoyang.\n'
            '• III - IV MMI: Getaran terasa nyata di dalam rumah seakan truk berlalu.\n'
            '• V - VI MMI: Getaran dirasakan semua penduduk, berpotensi kerusakan ringan.',
            style: TextStyle(fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}