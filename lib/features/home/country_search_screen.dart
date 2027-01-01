import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/app_svg_icon.dart';
import '../../core/widgets/country_flag_tile.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

class CountrySearchScreen extends ConsumerStatefulWidget {
  const CountrySearchScreen({super.key});

  @override
  ConsumerState<CountrySearchScreen> createState() =>
      _CountrySearchScreenState();
}

class _CountrySearchScreenState extends ConsumerState<CountrySearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final countries = ref.watch(countriesProvider);
    final filtered = countries.where((c) {
      final q = _query.toLowerCase();
      final localized = c.displayName(l10n.countryName(c.id)).toLowerCase();
      return localized.contains(q) ||
          c.name.toLowerCase().contains(q) ||
          c.region.toLowerCase().contains(q) ||
          l10n.placeName(c.region).toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(l10n.searchDestinations),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              controller: _controller,
              autofocus: true,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(12),
                  child: AppSvgIcon(
                    AppIcons.search,
                    size: 20,
                    color: Theme.of(context).hintColor,
                  ),
                ),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      l10n.noMatches(_query),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 2.7,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final c = filtered[i];
                      return CountryFlagTile(
                        countryId: c.id,
                        name: c.displayName(l10n.countryName(c.id)),
                        startingPrice: c.startingPrice,
                        imageUrl: c.imageUrl,
                        compact: true,
                        onTap: () => context.push('/home/country/${c.id}'),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
