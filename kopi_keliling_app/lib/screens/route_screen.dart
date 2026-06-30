import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:kopi_keliling_app/models/route_spot.dart';
import 'package:kopi_keliling_app/store/app_store.dart';
import 'package:kopi_keliling_app/widgets/common_widgets.dart';
import 'package:url_launcher/url_launcher.dart';

class RouteScreen extends StatefulWidget {
  const RouteScreen({super.key, required this.store});

  final AppStore store;

  @override
  State<RouteScreen> createState() => _RouteScreenState();
}

class _RouteScreenState extends State<RouteScreen> {
  GoogleMapController? _mapController;
  RouteSpot? _selectedSpot;
  String? _savedRoute;

  static const _defaultCenter = LatLng(-6.195106, 106.822933);

  bool get _supportsEmbeddedMap =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Widget build(BuildContext context) {
    final spots = widget.store.routes;
    final selected = _selectedSpot ?? (spots.isNotEmpty ? spots.first : null);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            widget.store.translate('today_route_title'),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          CardContainer(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 220,
                child: _supportsEmbeddedMap
                    ? GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: selected != null
                              ? LatLng(selected.lat, selected.lng)
                              : _defaultCenter,
                          zoom: 13.5,
                        ),
                        markers: _buildMarkers(spots),
                        onMapCreated: (controller) =>
                            _mapController = controller,
                        myLocationButtonEnabled: true,
                        zoomControlsEnabled: false,
                      )
                    : _MapFallback(
                        selected: selected,
                        spots: spots,
                        store: widget.store,
                      ),
              ),
            ),
          ),
          if (!_supportsEmbeddedMap)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                widget.store.translate('pc_maps_helper'),
                style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
              ),
            ),
          const SizedBox(height: 12),
          CardContainer(
            child: spots.isEmpty
                ? Text(widget.store.translate('no_route_alert'))
                : Column(
                    children: [
                      for (var i = 0; i < spots.length; i++) ...[
                        ListTile(
                           contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.place_outlined),
                          title: Text(spots[i].name),
                          subtitle: Text(
                            '${spots[i].distance} • ${spots[i].eta} • ${widget.store.translate('crowd_label', args: {'crowd': spots[i].crowd})}',
                          ),
                          trailing: selected?.name == spots[i].name
                              ? const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                )
                              : null,
                          onTap: () {
                            setState(() => _selectedSpot = spots[i]);
                            if (_mapController != null) {
                              _mapController!.animateCamera(
                                CameraUpdate.newLatLngZoom(
                                  LatLng(spots[i].lat, spots[i].lng),
                                  15,
                                ),
                              );
                            }
                          },
                        ),
                        if (i != spots.length - 1) const Divider(height: 20),
                      ],
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: selected == null
                ? null
                : () => _openGoogleMapsNavigation(selected),
            icon: const Icon(Icons.navigation),
            label: Text(widget.store.translate('start_nav_btn')),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: selected == null
                ? null
                : () {
                    setState(() => _savedRoute = selected.name);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(widget.store.translate('route_saved_success', args: {'name': selected.name})),
                      ),
                    );
                  },
            child: Text(widget.store.translate('save_route_btn')),
          ),
          if (_savedRoute != null) ...[
            const SizedBox(height: 8),
            Text(widget.store.translate('saved_route_display', args: {'route': _savedRoute!})),
          ],
        ],
      ),
    );
  }

  Set<Marker> _buildMarkers(List<RouteSpot> spots) {
    return {
      for (final spot in spots)
        Marker(
          markerId: MarkerId(spot.id ?? spot.name),
          position: LatLng(spot.lat, spot.lng),
          infoWindow: InfoWindow(
            title: spot.name,
            snippet: '${spot.distance} • ${widget.store.translate('crowd_label', args: {'crowd': spot.crowd})}',
          ),
          onTap: () => setState(() => _selectedSpot = spot),
        ),
    };
  }

  Future<void> _openGoogleMapsNavigation(RouteSpot spot) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${spot.lat},${spot.lng}&travelmode=driving',
    );
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.platformDefault,
      webOnlyWindowName: '_blank',
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.store.translate('cannot_open_maps'))),
      );
    }
  }
}

class _MapFallback extends StatelessWidget {
  const _MapFallback({required this.selected, required this.spots, required this.store});

  final RouteSpot? selected;
  final List<RouteSpot> spots;
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE8F5E9),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.map, size: 56, color: Color(0xFF4E342E)),
          const SizedBox(height: 8),
          Text(
            selected?.name ?? store.translate('select_route_loc'),
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          if (selected != null)
            Text(
              '${selected!.lat.toStringAsFixed(4)}, ${selected!.lng.toStringAsFixed(4)}',
              style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
            ),
          const SizedBox(height: 4),
          Text(
            store.translate('routes_available_count', args: {'count': '${spots.length}'}),
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
