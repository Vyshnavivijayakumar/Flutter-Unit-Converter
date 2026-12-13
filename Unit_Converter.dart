import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  // CONVERSION TESTS
  assert(convertUnit(1, 1000, 1) == 1000);
  assert(convertUnit(1, 1, 0.001) == 1000);

  assert(
    (convertTemperature(0, 'Celsius', 'Fahrenheit') - 32).abs() < 0.000001,
  );

  assert(
    (convertTemperature(0, 'Celsius', 'Kelvin') - 273.15).abs() < 0.000001,
  );

  debugPrint('All conversion tests passed!');

  runApp(const UnitConverterApp());
}

// UNIT MODEL
class Unit {
  final String name;
  final String symbol;
  final double factor;

  const Unit(this.name, this.symbol, this.factor);
}

class UnitFavorite {
  final Unit from;
  final Unit to;

  const UnitFavorite(this.from, this.to);
}

// UNIT DATA
const List<Unit> lengthUnits = [
  Unit('Kilometer', 'km', 1000),
  Unit('Meter', 'm', 1),
  Unit('Centimeter', 'cm', 0.01),
  Unit('Millimeter', 'mm', 0.001),
  Unit('Mile', 'mi', 1609.344),
  Unit('Foot', 'ft', 0.3048),
  Unit('Inch', 'in', 0.0254),
];

const List<Unit> weightUnits = [
  Unit('Kilogram', 'kg', 1),
  Unit('Gram', 'g', 0.001),
  Unit('Milligram', 'mg', 0.000001),
  Unit('Pound', 'lb', 0.45359237),
  Unit('Ounce', 'oz', 0.028349523125),
];

const List<Unit> temperatureUnits = [
  Unit('Celsius', '°C', 1),
  Unit('Fahrenheit', '°F', 1),
  Unit('Kelvin', 'K', 1),
];

// CONVERSION FUNCTIONS
double convertUnit(double value, double from, double to) {
  return value * from / to;
}

double toCelsius(double value, String unit) {
  switch (unit) {
    case 'Fahrenheit':
      return (value - 32) * 5 / 9;
    case 'Kelvin':
      return value - 273.15;
    default:
      return value;
  }
}

double fromCelsius(double value, String unit) {
  switch (unit) {
    case 'Fahrenheit':
      return value * 9 / 5 + 32;
    case 'Kelvin':
      return value + 273.15;
    default:
      return value;
  }
}

double convertTemperature(double value, String from, String to) {
  return fromCelsius(toCelsius(value, from), to);
}

// MAIN APP
class UnitConverterApp extends StatefulWidget {
  const UnitConverterApp({super.key});

  @override
  State<UnitConverterApp> createState() => _UnitConverterAppState();
}

class _UnitConverterAppState extends State<UnitConverterApp> {
  bool isDark = false;
  int totalConversions = 0;

  final Map<String, int> categoryCounts = {
    'Length': 0,
    'Weight': 0,
    'Temperature': 0,
  };

  void toggleTheme() {
    setState(() => isDark = !isDark);
  }

  void recordConversion(String category) {
    setState(() {
      totalConversions++;
      categoryCounts[category] = (categoryCounts[category] ?? 0) + 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Unit Converter',
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2457C5)),
        scaffoldBackgroundColor: const Color(0xFFF3F6FC),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF789CFF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: HomePage(
        isDark: isDark,
        onThemeChanged: toggleTheme,
        totalConversions: totalConversions,
        categoryCounts: categoryCounts,
        onConverted: recordConversion,
      ),
    );
  }
}

// HOME PAGE
class HomePage extends StatelessWidget {
  final bool isDark;
  final VoidCallback onThemeChanged;
  final int totalConversions;
  final Map<String, int> categoryCounts;
  final Function(String) onConverted;

  const HomePage({
    super.key,
    required this.isDark,
    required this.onThemeChanged,
    required this.totalConversions,
    required this.categoryCounts,
    required this.onConverted,
  });

  void openConverter(
    BuildContext context,
    String title,
    String category,
    List<Unit> units,
    bool isTemperature,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ConverterPage(
          title: title,
          category: category,
          units: units,
          isTemperature: isTemperature,
          onConverted: onConverted,
          isDark: isDark,
          onThemeChanged: onThemeChanged,
        ),
      ),
    );
  }

  Widget categoryCard(
    BuildContext context,
    String title,
    String subtitle,
    String category,
    IconData icon,
    Color color,
    List<Unit> units,
    bool isTemperature,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () =>
            openConverter(context, title, category, units, isTemperature),
        child: Padding(
          padding: const EdgeInsets.all(19),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: color.withOpacity(0.13),
                child: Icon(icon, color: color, size: 29),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${categoryCounts[category] ?? 0} conversions',
                      style: TextStyle(
                        fontSize: 11,
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 17),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Unit Converter',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: onThemeChanged,
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            tooltip: 'Change theme',
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutPage()),
              );
            },
            icon: const Icon(Icons.help_outline),
            tooltip: 'Help and About',
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 550),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2457C5), Color(0xFF6595F5)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.swap_horiz_rounded,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Convert Anything.',
                    style: TextStyle(fontSize: 29, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Your simple and smart conversion assistant.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(19),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0xFFE8EEFF),
                            child: Icon(
                              Icons.analytics_outlined,
                              color: Color(0xFF2457C5),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Total Conversions'),
                                Text(
                                  '$totalConversions',
                                  style: const TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.trending_up,
                            color: Colors.green,
                            size: 28,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'Choose a category',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  categoryCard(
                    context,
                    'Length Converter',
                    'Kilometer, Meter, Mile and more',
                    'Length',
                    Icons.straighten,
                    Colors.blue,
                    lengthUnits,
                    false,
                  ),
                  categoryCard(
                    context,
                    'Weight Converter',
                    'Kilogram, Gram, Pound and more',
                    'Weight',
                    Icons.monitor_weight_outlined,
                    Colors.deepPurple,
                    weightUnits,
                    false,
                  ),
                  categoryCard(
                    context,
                    'Temperature Converter',
                    'Celsius, Fahrenheit and Kelvin',
                    'Temperature',
                    Icons.thermostat,
                    Colors.deepOrange,
                    temperatureUnits,
                    true,
                  ),
                  const SizedBox(height: 25),
                  Center(
                    child: Text(
                      'Simple  •  Fast  •  Accurate',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// SEARCH UNIT DIALOG
class UnitSearchDialog extends StatefulWidget {
  final List<Unit> units;
  final Unit selected;

  const UnitSearchDialog({
    super.key,
    required this.units,
    required this.selected,
  });

  @override
  State<UnitSearchDialog> createState() => _UnitSearchDialogState();
}

class _UnitSearchDialogState extends State<UnitSearchDialog> {
  String searchText = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.units.where((unit) {
      return unit.name.toLowerCase().contains(searchText.toLowerCase()) ||
          unit.symbol.toLowerCase().contains(searchText.toLowerCase());
    }).toList();

    return AlertDialog(
      title: const Text('Search Units'),
      content: SizedBox(
        width: 350,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Search a unit...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() => searchText = value);
              },
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 230,
              child: filtered.isEmpty
                  ? const Center(child: Text('No units found'))
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final unit = filtered[index];
                        return ListTile(
                          title: Text(unit.name),
                          subtitle: Text(unit.symbol),
                          trailing: unit == widget.selected
                              ? const Icon(
                                  Icons.check_circle,
                                  color: Colors.blue,
                                )
                              : null,
                          onTap: () {
                            Navigator.pop(context, unit);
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

// CONVERTER PAGE
class ConverterPage extends StatefulWidget {
  final String title;
  final String category;
  final List<Unit> units;
  final bool isTemperature;
  final Function(String) onConverted;
  final bool isDark;
  final VoidCallback onThemeChanged;

  const ConverterPage({
    super.key,
    required this.title,
    required this.category,
    required this.units,
    required this.isTemperature,
    required this.onConverted,
    required this.isDark,
    required this.onThemeChanged,
  });

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final TextEditingController controller = TextEditingController();

  late Unit fromUnit;
  late Unit toUnit;

  double? result;
  String? errorMessage;

  final List<String> conversionHistory = [];
  final List<UnitFavorite> favorites = [];

  @override
  void initState() {
    super.initState();
    fromUnit = widget.units[0];
    toUnit = widget.units[1];
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  String formatNumber(double value) {
    return value.toStringAsFixed(4);
  }

  bool calculate() {
    final value = double.tryParse(controller.text.trim());

    if (value == null || !value.isFinite) {
      setState(() {
        result = null;
        errorMessage = 'Please enter a valid number.';
      });
      return false;
    }

    if (widget.isTemperature && toCelsius(value, fromUnit.name) < -273.15) {
      setState(() {
        result = null;
        errorMessage = 'Temperature cannot be below absolute zero.';
      });
      return false;
    }

    final converted = widget.isTemperature
        ? convertTemperature(value, fromUnit.name, toUnit.name)
        : convertUnit(value, fromUnit.factor, toUnit.factor);

    if (!converted.isFinite) {
      setState(() {
        result = null;
        errorMessage = 'Result is outside the supported range.';
      });
      return false;
    }

    setState(() {
      result = converted;
      errorMessage = null;
    });

    return true;
  }

  void performConversion() {
    if (!calculate()) return;

    final value = double.parse(controller.text.trim());

    final entry =
        '${formatNumber(value)} ${fromUnit.symbol} → '
        '${formatNumber(result!)} ${toUnit.symbol}';

    setState(() {
      conversionHistory.insert(0, entry);
      if (conversionHistory.length > 10) {
        conversionHistory.removeLast();
      }
    });

    widget.onConverted(widget.category);
  }

  void swapUnits() {
    setState(() {
      final temp = fromUnit;
      fromUnit = toUnit;
      toUnit = temp;
    });

    if (controller.text.trim().isNotEmpty) {
      calculate();
    }
  }

  Future<void> searchUnit(bool isFrom) async {
    final current = isFrom ? fromUnit : toUnit;

    final selected = await showDialog<Unit>(
      context: context,
      builder: (_) => UnitSearchDialog(units: widget.units, selected: current),
    );

    if (selected != null) {
      setState(() {
        if (isFrom) {
          fromUnit = selected;
        } else {
          toUnit = selected;
        }
      });

      if (controller.text.trim().isNotEmpty) {
        calculate();
      }
    }
  }

  void addFavorite() {
    final exists = favorites.any(
      (favorite) => favorite.from == fromUnit && favorite.to == toUnit,
    );

    if (exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This combination is already saved.')),
      );
      return;
    }

    setState(() {
      favorites.add(UnitFavorite(fromUnit, toUnit));
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Favorite combination saved!')),
    );
  }

  void copyResult() {
    if (result == null) return;

    final text = '${formatNumber(result!)} ${toUnit.symbol}';

    Clipboard.setData(ClipboardData(text: text));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Result copied to clipboard!')),
    );
  }

  Widget unitSelector({
    required String label,
    required Unit selected,
    required ValueChanged<Unit?> onChanged,
    required VoidCallback onSearch,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<Unit>(
                value: selected,
                isExpanded: true,
                decoration: InputDecoration(
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                items: widget.units.map((unit) {
                  return DropdownMenuItem<Unit>(
                    value: unit,
                    child: Text(
                      '${unit.name} (${unit.symbol})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: onChanged,
              ),
            ),
            const SizedBox(width: 5),
            IconButton(
              onPressed: onSearch,
              tooltip: 'Search units',
              icon: const Icon(Icons.search),
            ),
          ],
        ),
      ],
    );
  }

  Widget historyCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.history),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Conversion History',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                ),
                if (conversionHistory.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      setState(() => conversionHistory.clear());
                    },
                    child: const Text('Clear'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (conversionHistory.isEmpty)
              const Padding(
                padding: EdgeInsets.all(15),
                child: Center(child: Text('No recent conversions yet.')),
              )
            else
              ...conversionHistory.map(
                (entry) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.swap_horiz, color: Colors.blue),
                  title: Text(entry, style: const TextStyle(fontSize: 13)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget favoritesCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.favorite, color: Colors.red),
                SizedBox(width: 8),
                Text(
                  'Favorite Conversions',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (favorites.isEmpty)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Save your frequently used units here.'),
              )
            else
              ...favorites.map(
                (favorite) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.bookmark, color: Colors.orange),
                  title: Text(
                    '${favorite.from.symbol} → ${favorite.to.symbol}',
                  ),
                  subtitle: Text(
                    '${favorite.from.name} to ${favorite.to.name}',
                  ),
                  onTap: () {
                    setState(() {
                      fromUnit = favorite.from;
                      toUnit = favorite.to;
                    });

                    if (controller.text.trim().isNotEmpty) {
                      calculate();
                    }
                  },
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        favorites.remove(favorite);
                      });
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            onPressed: widget.onThemeChanged,
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
            tooltip: 'Change theme',
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 550),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Enter Value',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: controller,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Enter a number',
                              prefixIcon: const Icon(Icons.edit),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                            ),
                            onChanged: (_) => calculate(),
                          ),
                          const SizedBox(height: 20),
                          unitSelector(
                            label: 'From',
                            selected: fromUnit,
                            onChanged: (unit) {
                              if (unit == null) return;
                              setState(() => fromUnit = unit);
                              if (controller.text.trim().isNotEmpty) {
                                calculate();
                              }
                            },
                            onSearch: () => searchUnit(true),
                          ),
                          const SizedBox(height: 10),
                          Center(
                            child: IconButton.filled(
                              onPressed: swapUnits,
                              icon: const Icon(Icons.swap_vert),
                              tooltip: 'Swap units',
                            ),
                          ),
                          const SizedBox(height: 10),
                          unitSelector(
                            label: 'To',
                            selected: toUnit,
                            onChanged: (unit) {
                              if (unit == null) return;
                              setState(() => toUnit = unit);
                              if (controller.text.trim().isNotEmpty) {
                                calculate();
                              }
                            },
                            onSearch: () => searchUnit(false),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 50,
                            child: ElevatedButton.icon(
                              onPressed: performConversion,
                              icon: const Icon(Icons.calculate),
                              label: const Text(
                                'Convert',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2457C5),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(13),
                                ),
                              ),
                            ),
                          ),
                          if (errorMessage != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              errorMessage!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ],
                          if (result != null) ...[
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.all(18),
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .primaryContainer,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  const Text(
                                    'Converted Result',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    '${formatNumber(result!)} ${toUnit.symbol}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  OutlinedButton.icon(
                                    onPressed: copyResult,
                                    icon: const Icon(Icons.copy),
                                    label: const Text('Copy Result'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: addFavorite,
                            icon: const Icon(Icons.favorite_border),
                            label: const Text('Save Favorite'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  historyCard(),
                  const SizedBox(height: 14),
                  favoritesCard(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// HELP AND ABOUT PAGE
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  Widget infoTile(IconData icon, String title, String description) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(description),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & About')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 550),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Icon(
                Icons.swap_horiz_rounded,
                size: 65,
                color: Colors.blue,
              ),
              const SizedBox(height: 15),
              const Text(
                'Unit Converter',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'A simple application to convert different measurement units.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                'How to use',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              infoTile(
                Icons.category,
                'Choose a category',
                'Select Length, Weight or Temperature.',
              ),
              infoTile(
                Icons.edit,
                'Enter a value',
                'Type the number you want to convert.',
              ),
              infoTile(
                Icons.swap_horiz,
                'Select units',
                'Choose your starting and target units.',
              ),
              infoTile(
                Icons.calculate,
                'Convert',
                'Press Convert to see the result.',
              ),
              infoTile(
                Icons.favorite,
                'Save favorites',
                'Save unit combinations you use frequently.',
              ),
              infoTile(
                Icons.copy,
                'Copy result',
                'Copy the converted value to your clipboard.',
              ),
              const Divider(),
              const Center(
                child: Text(
                  'Developed using Flutter & Dart',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 8),
              const Center(child: Text('Version 2.0')),
            ],
          ),
        ),
      ),
    );
  }
}
