// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/weather_service.dart';
import '../state/weather_controller.dart';

/// Caja del clima: temperatura, amanecer, atardecer, UV y viento.
class WeatherCard extends StatefulWidget {
  const WeatherCard({super.key});

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  final _city = TextEditingController();

  @override
  void dispose() {
    _city.dispose();
    super.dispose();
  }

  IconData _icon(WeatherData d) => switch (d.kind) {
        WeatherKind.clear => d.isDay ? Icons.wb_sunny_outlined : Icons.nightlight_outlined,
        WeatherKind.partly => Icons.wb_cloudy_outlined,
        WeatherKind.cloudy => Icons.cloud_outlined,
        WeatherKind.fog => Icons.foggy,
        WeatherKind.drizzle || WeatherKind.rain || WeatherKind.showers => Icons.grain,
        WeatherKind.snow => Icons.ac_unit,
        WeatherKind.storm => Icons.thunderstorm_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final w = context.watch<WeatherController>();
    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Clima', style: text.titleMedium),
                if (w.status == WeatherStatus.ready) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(w.place,
                        overflow: TextOverflow.ellipsis, style: text.bodySmall),
                  ),
                ],
                const Spacer(),
                if (w.status == WeatherStatus.ready)
                  IconButton(
                    tooltip: 'Actualizar',
                    icon: const Icon(Icons.refresh),
                    onPressed: w.refresh,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (w.status == WeatherStatus.loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: LinearProgressIndicator(),
              )
            else if (w.status == WeatherStatus.ready && w.data != null)
              _Ready(data: w.data!, icon: _icon(w.data!))
            else
              _Ask(controller: w, city: _city),
            const SizedBox(height: 8),
            Text(
              'Tu ubicación solo se usa para pedir el clima a Open-Meteo.com y no se guarda.',
              style: text.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Ask extends StatelessWidget {
  const _Ask({required this.controller, required this.city});
  final WeatherController controller;
  final TextEditingController city;

  @override
  Widget build(BuildContext context) {
    final msg = controller.message;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (msg.isNotEmpty &&
            controller.status != WeatherStatus.idle)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(msg),
          ),
        FilledButton.tonalIcon(
          onPressed: controller.useDeviceLocation,
          icon: const Icon(Icons.my_location),
          label: const Text('Usar mi ubicación'),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: city,
          textInputAction: TextInputAction.search,
          onSubmitted: controller.useCity,
          decoration: InputDecoration(
            hintText: 'O escribe una ciudad…',
            border: const OutlineInputBorder(),
            isDense: true,
            suffixIcon: IconButton(
              tooltip: 'Buscar',
              icon: const Icon(Icons.search),
              onPressed: () => controller.useCity(city.text),
            ),
          ),
        ),
      ],
    );
  }
}

class _Ready extends StatelessWidget {
  const _Ready({required this.data, required this.icon});
  final WeatherData data;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    Widget stat(IconData i, String label, String value) => SizedBox(
          width: 140,
          child: Row(
            children: [
              Icon(i, size: 20, color: scheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: text.labelSmall),
                    Text(value, style: text.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 40, color: scheme.primary),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${data.temperature.round()}°C',
                    style: text.headlineMedium),
                Text(
                  '${data.description} · sensación ${data.apparent.round()}°C',
                  style: text.bodySmall,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            stat(Icons.wb_twilight, 'Amanecer', data.sunrise),
            stat(Icons.nights_stay_outlined, 'Atardecer', data.sunset),
            stat(Icons.air, 'Viento',
                '${data.windKmh.round()} km/h ${data.windDirection}'),
            stat(Icons.wb_sunny_outlined, 'UV máx. hoy',
                '${data.uvMax.toStringAsFixed(1)} · ${data.uvLevel}'),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: data.uvPercent / 100,
                  minHeight: 8,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text('${data.uvPercent} % UV', style: text.labelMedium),
          ],
        ),
      ],
    );
  }
}
