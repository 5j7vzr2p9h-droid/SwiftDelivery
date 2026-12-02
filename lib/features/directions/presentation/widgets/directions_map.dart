import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/constants/numerical_values.dart';
import '../../../../core/entities/device_position_entity.dart';
import '../../../../core/entities/geo_point_entity.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../orders/domain/entities/delivery_address_entity.dart';
import '../viewmodels/directions_viewmodel/directions_state.dart';

/// The route on the map, with the camera following the rider until they move the map themselves.
final class const DirectionsMap(
  /// Null while the route is loading.
  final RouteGetSuccessState? _route,
  {
    super.key,
    required final ValueListenable<DevicePositionEntity?> _riderPosition,
    required final DeliveryAddressEntity _address
  }
) extends StatefulWidget {

  @override
  State<DirectionsMap> createState() => _DirectionsMapState();
}

final class _DirectionsMapState extends State<DirectionsMap> {
  static const double _followZoom = 17.0,
    _followTilt = 45.0;
  /// Google's own blue, as the brand's color can blend with the map's roads (e.g. a yellow brand).
  static const Color _routeColor = Color(0xFF1A73E8);

  final ValueNotifier<bool> _isFollowingRider = ValueNotifier<bool>(true);
  GoogleMapController? _controller;
  /// Kept while standing still, where the device can't tell the heading.
  double _bearing = 0.0;

  @override
  void initState(){
    super.initState();
    widget._riderPosition.addListener(_onRiderMoved);
  }

  @override
  void dispose(){
    widget._riderPosition.removeListener(_onRiderMoved);
    _isFollowingRider.dispose();
    _controller?.dispose();
    super.dispose();
  }

  void _onRiderMoved(){
    if(_isFollowingRider.value)
      _moveToRider();
  }

  void _moveToRider(){
    final DevicePositionEntity? position = widget._riderPosition.value;
    if(position == null) return;

    _bearing = position.heading ?? _bearing;
    _controller?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: position.point.latLng,
          zoom: _followZoom,
          // Turned to where the rider is heading, like a navigation app.
          bearing: _bearing,
          tilt: _followTilt
        )
      )
    );
  }

  void _followRider(){
    _isFollowingRider.value = true;
    _moveToRider();
  }

  void _showWholeRoute(){
    final RouteGetSuccessState? route = widget._route;
    if(route == null) return;

    _isFollowingRider.value = false;
    _controller?.animateCamera(
      CameraUpdate.newLatLngBounds(
        _boundsOf(<GeoPointEntity>[...route.remainingPoints, route.destination]),
        64.0
      )
    );
  }

  LatLngBounds _boundsOf(List<GeoPointEntity> points){
    double south = points.first.latitude, north = south,
      west = points.first.longitude, east = west;
    for(final GeoPointEntity point in points){
      south = math.min(south, point.latitude);
      north = math.max(north, point.latitude);
      west = math.min(west, point.longitude);
      east = math.max(east, point.longitude);
    }
    return LatLngBounds(southwest: LatLng(south, west), northeast: LatLng(north, east));
  }

  @override
  Stack build(BuildContext context){
    final RouteGetSuccessState? route = widget._route;
    return Stack(
      children: <Widget>[
        Listener(
          // The rider moved the map to look around, so it stops following them until they ask again.
          onPointerDown: (PointerDownEvent _) => _isFollowingRider.value = false,
          child: GoogleMap(
            initialCameraPosition: CameraPosition(
              // Known before the map is shown, the route is only fetched from the rider's position.
              target: (widget._riderPosition.value?.point ?? route?.destination)?.latLng ?? const LatLng(0.0, 0.0),
              zoom: _followZoom
            ),
            onMapCreated: (GoogleMapController controller){
              _controller = controller;
              _moveToRider();
            },
            // The rider's blue dot, drawn by the map itself with the heading.
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            polylines: <Polyline>{
              if(route != null)
                Polyline(
                  polylineId: const PolylineId("route"),
                  points: route.remainingPoints.map<LatLng>((GeoPointEntity point) => point.latLng).toList(),
                  color: _routeColor,
                  width: 6,
                  jointType: .round,
                  startCap: .roundCap,
                  endCap: .roundCap
                )
            },
            markers: <Marker>{
              if(route != null)
                Marker(
                  markerId: const MarkerId("customer"),
                  position: route.destination.latLng,
                  infoWindow: InfoWindow(title: widget._address.description)
                )
            }
          )
        ),
        PositionedDirectional(
          end: pageContentPadding,
          bottom: pageContentPadding,
          child: Column(
            mainAxisSize: .min,
            spacing: defaultItemsSeparator,
            children: <Widget>[
              if(route != null)
                _MapButton(
                  icon: Icons.route_rounded,
                  tooltip: context.l10n.showWholeRoute,
                  onPressed: _showWholeRoute
                ),
              ValueListenableBuilder<bool>(
                valueListenable: _isFollowingRider,
                builder: (BuildContext context, bool isFollowingRider, Widget? _)
                => isFollowingRider
                  ? const SizedBox.shrink()
                  : _MapButton(
                    icon: Icons.navigation_rounded,
                    tooltip: context.l10n.followMyLocation,
                    onPressed: _followRider
                  )
              )
            ]
          )
        )
      ]
    );
  }
}

// Not floating action buttons, whose shared hero tag throws with two of them on the page.
final class const _MapButton({
  required final IconData _icon,
  required final String _tooltip,
  required final VoidCallback _onPressed
}) extends StatelessWidget {

  @override
  Material build(BuildContext context)
  => Material(
    color: Theme.of(context).colorScheme.surface,
    shape: const CircleBorder(),
    elevation: 3.0,
    child: IconButton(
      onPressed: _onPressed,
      tooltip: _tooltip,
      iconSize: 26.0,
      padding: const EdgeInsets.all(12.0),
      color: Theme.of(context).colorScheme.onSurface,
      icon: Icon(_icon)
    )
  );
}

extension on GeoPointEntity{
  LatLng get latLng => LatLng(latitude, longitude);
}
