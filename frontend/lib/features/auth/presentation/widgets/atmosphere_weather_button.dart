import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_controller.dart';
import 'package:url_launcher/url_launcher.dart';

/// Explains the live sky and provides the weather provider's attribution.
class AtmosphereWeatherButton extends StatelessWidget {
  const AtmosphereWeatherButton({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AtmosphereScope.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final conditions = controller.conditions;
        final weather = conditions.current;
        final english = Localizations.localeOf(context).languageCode == 'en';
        final phase = switch (conditions.phase) {
          SkyPhase.sunrise => english ? 'Sunrise' : 'Matahari terbit',
          SkyPhase.day => english ? 'Daytime' : 'Siang',
          SkyPhase.afternoon => english ? 'Afternoon' : 'Sore',
          SkyPhase.sunset => english ? 'Sunset' : 'Senja',
          SkyPhase.night => english ? 'Night' : 'Malam',
        };
        final description = switch (conditions.kind) {
          SkyWeather.unknown =>
            english ? 'Weather unavailable' : 'Cuaca belum tersedia',
          SkyWeather.clear => english ? 'Clear' : 'Cerah',
          SkyWeather.cloudy => english ? 'Partly cloudy' : 'Berawan',
          SkyWeather.overcast => english ? 'Overcast' : 'Mendung',
          SkyWeather.fog => english ? 'Fog' : 'Berkabut',
          SkyWeather.drizzle => english ? 'Drizzle' : 'Gerimis',
          SkyWeather.rain => english ? 'Rain' : 'Hujan',
          SkyWeather.snow => english ? 'Snow' : 'Salju',
          SkyWeather.storm => english ? 'Thunderstorm' : 'Badai petir',
          SkyWeather.hail =>
            english ? 'Thunderstorm with hail' : 'Badai dan hujan es',
        };
        final icon = switch (conditions.kind) {
          SkyWeather.drizzle || SkyWeather.rain => Icons.water_drop_outlined,
          SkyWeather.storm || SkyWeather.hail => Icons.thunderstorm_outlined,
          SkyWeather.snow => Icons.ac_unit_rounded,
          SkyWeather.fog => Icons.foggy,
          SkyWeather.cloudy || SkyWeather.overcast => Icons.cloud_outlined,
          _ =>
            conditions.night
                ? Icons.nightlight_outlined
                : Icons.wb_sunny_outlined,
        };
        final temperature = weather?.temperature;
        final summary =
            '$phase · $description${temperature == null ? '' : ' · ${temperature.round()}°C'}';
        final time =
            '${conditions.now.hour.toString().padLeft(2, '0')}:${conditions.now.minute.toString().padLeft(2, '0')}';
        return PopupMenuButton<String>(
          key: const ValueKey('atmosphere-weather-button'),
          tooltip:
              '$time · $summary${controller.isPreview ? (english ? ' · Preview' : ' · Pratinjau') : ''}',
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xF21A2B45)
                  : const Color(0xF7FFFFFF),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFFE6EDF9)
                      : const Color(0xFF17325F),
                ),
                if (MediaQuery.sizeOf(context).width >= 1280) ...[
                  const SizedBox(width: 7),
                  Text(
                    time,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFFE6EDF9)
                          : const Color(0xFF17325F),
                    ),
                  ),
                ],
              ],
            ),
          ),
          onSelected: (value) async {
            if (value == 'live') {
              controller.useLiveWeather();
            } else if (value == 'preview') {
              _showSceneOptions(context, controller, english);
            } else if (value == 'source') {
              await launchUrl(
                Uri.parse('https://open-meteo.com/'),
                mode: LaunchMode.externalApplication,
              );
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem<String>(
              enabled: false,
              child: Text('$time · $summary'),
            ),
            if (weather != null && !controller.isPreview) ...[
              PopupMenuItem<String>(
                enabled: false,
                child: Text(
                  '${weather.location ?? ''}\n${english ? 'Approximate network location' : 'Perkiraan lokasi jaringan'}'
                      .trim(),
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              PopupMenuItem<String>(
                value: 'source',
                child: Text(
                  english
                      ? 'Weather by Open-Meteo ↗'
                      : 'Cuaca oleh Open-Meteo ↗',
                ),
              ),
            ] else if (!controller.isPreview)
              PopupMenuItem<String>(
                enabled: false,
                child: Text(
                  english
                      ? 'The sky follows your device time.'
                      : 'Suasana mengikuti waktu perangkat.',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            const PopupMenuDivider(),
            PopupMenuItem<String>(
              value: 'preview',
              child: Text(
                english
                    ? 'Preview time & weather…'
                    : 'Pratinjau waktu & cuaca…',
              ),
            ),
            if (controller.isPreview)
              PopupMenuItem<String>(
                value: 'live',
                child: Text(
                  english
                      ? 'Follow local time & weather'
                      : 'Ikuti waktu & cuaca setempat',
                ),
              ),
          ],
        );
      },
    );
  }
}

void _showSceneOptions(
  BuildContext context,
  AtmosphereController controller,
  bool english,
) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(english ? 'Preview the landscape' : 'Pratinjau suasana'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(english ? 'Time of day' : 'Waktu'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final phase in SkyPhase.values)
                      ChoiceChip(
                        label: Text(_phaseName(phase, english)),
                        selected: controller.conditions.phase == phase,
                        onSelected: (_) => controller.preview(phase: phase),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(english ? 'Weather' : 'Cuaca'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final weather in [
                      SkyWeather.clear,
                      SkyWeather.cloudy,
                      SkyWeather.fog,
                      SkyWeather.drizzle,
                      SkyWeather.rain,
                      SkyWeather.storm,
                      SkyWeather.snow,
                    ])
                      ChoiceChip(
                        label: Text(_weatherName(weather, english)),
                        selected: controller.conditions.kind == weather,
                        onSelected: (_) => controller.preview(weather: weather),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  english
                      ? 'Preview stays active until you return to local weather.'
                      : 'Pratinjau aktif sampai Anda kembali mengikuti cuaca setempat.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            controller.useLiveWeather();
            Navigator.pop(dialogContext);
          },
          child: Text(english ? 'Use local weather' : 'Cuaca setempat'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(english ? 'View landscape' : 'Lihat suasana'),
        ),
      ],
    ),
  );
}

String _phaseName(SkyPhase phase, bool english) => switch (phase) {
  SkyPhase.sunrise => english ? 'Sunrise' : 'Matahari terbit',
  SkyPhase.day => english ? 'Day' : 'Siang',
  SkyPhase.afternoon => english ? 'Afternoon' : 'Sore',
  SkyPhase.sunset => english ? 'Sunset' : 'Senja',
  SkyPhase.night => english ? 'Night' : 'Malam',
};

String _weatherName(SkyWeather kind, bool english) => switch (kind) {
  SkyWeather.clear => english ? 'Clear' : 'Cerah',
  SkyWeather.cloudy => english ? 'Cloudy' : 'Berawan',
  SkyWeather.fog => english ? 'Fog' : 'Berkabut',
  SkyWeather.drizzle => english ? 'Drizzle' : 'Gerimis',
  SkyWeather.rain => english ? 'Rain' : 'Hujan',
  SkyWeather.storm => english ? 'Storm' : 'Badai',
  SkyWeather.snow => english ? 'Snow' : 'Salju',
  _ => english ? 'Overcast' : 'Mendung',
};
