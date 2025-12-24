import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../config/app_colors.dart';
import '../../../providers/host_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/favorite_provider.dart';
import '../../../../data/models/host_model.dart';
import '../host_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final favoriteProvider = context.read<FavoriteProvider>();
      context.read<HostProvider>().fetchAllHosts();
      // Cargar favoritos para que las cards puedan verificar el estado
      if (authProvider.currentUser != null) {
        favoriteProvider.loadFavorites(authProvider.currentUser!.id);
      }
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (!mounted) return;
    setState(() {
      _searchQuery = _searchController.text.toLowerCase().trim();
    });
  }

  List<HostModel> _filterHosts(List<HostModel> hosts) {
    if (hosts.isEmpty) {
      return hosts;
    }

    if (_searchQuery.isEmpty) {
      return hosts;
    }

    return hosts.where((host) {
      try {
        final nameMatch =
            host.name.isNotEmpty &&
            host.name.toLowerCase().contains(_searchQuery);
        final cityMatch =
            host.city.isNotEmpty &&
            host.city.toLowerCase().contains(_searchQuery);
        final descriptionMatch =
            host.description.isNotEmpty &&
            host.description.toLowerCase().contains(_searchQuery);
        final servicesMatch =
            host.services.isNotEmpty &&
            host.services.any(
              (service) =>
                  service.isNotEmpty &&
                  service.toLowerCase().contains(_searchQuery),
            );

        return nameMatch || cityMatch || descriptionMatch || servicesMatch;
      } catch (e) {
        // Si hay algún error con un host específico, lo excluimos del filtro
        return false;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final hostProvider = context.watch<HostProvider>();

    // Asegurar que _searchQuery siempre tenga un valor válido
    final searchQuery = _searchQuery;
    final filteredHosts = _filterHosts(hostProvider.hosts);

    return Scaffold(
      backgroundColor: Colors.white,
      body: hostProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : hostProvider.error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error al cargar hosts',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<HostProvider>().fetchAllHosts();
                    },
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            )
          : hostProvider.hosts.isEmpty
          ? const Center(child: Text('No hay hosts disponibles'))
          : RefreshIndicator(
              onRefresh: () async {
                await context.read<HostProvider>().fetchAllHosts();
              },
              child: CustomScrollView(
                slivers: [
                  // Header personalizado
                  SliverToBoxAdapter(child: _buildHeader(authProvider)),

                  // Barra de búsqueda
                  SliverToBoxAdapter(child: _buildSearchBar(searchQuery)),

                  // Mostrar resultados de búsqueda o contenido normal
                  if (searchQuery.isNotEmpty) ...[
                    // Resultados de búsqueda
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      sliver: SliverToBoxAdapter(
                        child: Text(
                          '${filteredHosts.length} resultado${filteredHosts.length != 1 ? 's' : ''} encontrado${filteredHosts.length != 1 ? 's' : ''}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    // Grid de hosts filtrados
                    SliverPadding(
                      padding: const EdgeInsets.all(16),
                      sliver: filteredHosts.isEmpty
                          ? SliverToBoxAdapter(
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(32),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.search_off,
                                        size: 64,
                                        color: AppColors.textTertiary,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'No se encontraron resultados',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Intenta con otros términos de búsqueda',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: AppColors.textSecondary,
                                            ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          : SliverGrid(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    childAspectRatio: 0.7,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                  ),
                              delegate: SliverChildBuilderDelegate((
                                context,
                                index,
                              ) {
                                final host = filteredHosts[index];
                                return _SmallHostCard(host: host);
                              }, childCount: filteredHosts.length),
                            ),
                    ),
                  ] else ...[
                    // Filtros
                    SliverToBoxAdapter(child: _buildFilters()),

                    // Recomendados (solo si hay hosts)
                    if (hostProvider.hosts.isNotEmpty)
                      SliverToBoxAdapter(
                        child: _buildRecommendedSection(hostProvider),
                      ),

                    // Explorar por planes
                    SliverToBoxAdapter(child: _buildExplorePlans()),

                    // Descubre más
                    SliverToBoxAdapter(child: _buildDiscoverMore()),

                    // Grid de hosts
                    SliverPadding(
                      padding: const EdgeInsets.all(16),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.7,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final host = hostProvider.hosts[index];
                          return _SmallHostCard(host: host);
                        }, childCount: hostProvider.hosts.length),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  // Header con saludo y corazón
  Widget _buildHeader(AuthProvider authProvider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          const Icon(Icons.favorite, color: AppColors.primary, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hola, ${authProvider.currentUser?.name.split(' ').first ?? "Usuario"}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  // Barra de búsqueda
  Widget _buildSearchBar(String searchQuery) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Buscar compañantes, ciudad...',
            prefixIcon: const Icon(
              Icons.search,
              color: AppColors.textSecondary,
            ),
            suffixIcon: searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(
                      Icons.clear,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () {
                      _searchController.clear();
                    },
                  )
                : Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.tune, color: Colors.white),
                  ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ),
    );
  }

  // Filtros (Madrid, Tipo, Precio)
  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _FilterChip(
            icon: Icons.location_on,
            label: 'Madrid',
            isSelected: true,
          ),
          const SizedBox(width: 8),
          _FilterChip(
            icon: Icons.category_outlined,
            label: 'Tipo',
            isSelected: false,
          ),
          const SizedBox(width: 8),
          _FilterChip(
            icon: Icons.attach_money,
            label: 'Precio',
            isSelected: false,
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.access_time, color: AppColors.textSecondary),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  // Sección Recomendados
  Widget _buildRecommendedSection(HostProvider hostProvider) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recomendados',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              TextButton(onPressed: () {}, child: const Text('Ver todo')),
            ],
          ),
        ),
        SizedBox(
          height: 380,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: hostProvider.hosts.take(5).length,
            itemBuilder: (context, index) {
              final host = hostProvider.hosts[index];
              return _RecommendedHostCard(host: host);
            },
          ),
        ),
      ],
    );
  }

  // Explorar por planes
  Widget _buildExplorePlans() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 12),
          child: Text(
            'Explorar por planes',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        SizedBox(
          height: 100,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: const [
              _PlanIcon(icon: '🍽️', label: 'Cena/Comida'),
              _PlanIcon(icon: '🎬', label: 'Cine'),
              _PlanIcon(icon: '🎉', label: 'Eventos'),
              _PlanIcon(icon: '🎨', label: 'Arte libre'),
            ],
          ),
        ),
      ],
    );
  }

  // Descubre más
  Widget _buildDiscoverMore() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Text(
        'Descubre más',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

// Filter Chip personalizado
class _FilterChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;

  const _FilterChip({
    required this.icon,
    required this.label,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.divider,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 18,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// Plan Icon
class _PlanIcon extends StatelessWidget {
  final String icon;
  final String label;

  const _PlanIcon({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(icon, style: const TextStyle(fontSize: 28)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// Card grande para Recomendados
class _RecommendedHostCard extends StatefulWidget {
  final HostModel host;

  const _RecommendedHostCard({required this.host});

  @override
  State<_RecommendedHostCard> createState() => _RecommendedHostCardState();
}

class _RecommendedHostCardState extends State<_RecommendedHostCard> {
  bool _isFavorite = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkFavorite();
  }

  Future<void> _checkFavorite() async {
    final authProvider = context.read<AuthProvider>();
    final favoriteProvider = context.read<FavoriteProvider>();
    
    if (authProvider.currentUser != null) {
      final isFav = favoriteProvider.isFavoriteLocal(widget.host.id);
      if (mounted) {
        setState(() {
          _isFavorite = isFav;
        });
      }
    }
  }

  Future<void> _toggleFavorite() async {
    if (_isLoading) return;

    final authProvider = context.read<AuthProvider>();
    final favoriteProvider = context.read<FavoriteProvider>();

    if (authProvider.currentUser == null) return;

    setState(() => _isLoading = true);

    try {
      if (_isFavorite) {
        await favoriteProvider.removeFavorite(
          userId: authProvider.currentUser!.id,
          hostId: widget.host.id,
        );
        if (mounted) {
          setState(() {
            _isFavorite = false;
          });
        }
      } else {
        await favoriteProvider.addFavorite(
          userId: authProvider.currentUser!.id,
          hostId: widget.host.id,
        );
        if (mounted) {
          setState(() {
            _isFavorite = true;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      margin: const EdgeInsets.only(right: 16),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => HostDetailScreen(host: widget.host),
              ),
            );
          },
          child: Stack(
            children: [
              // Imagen de fondo
              CachedNetworkImage(
                imageUrl: widget.host.avatarUrl,
                height: 380,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: AppColors.surface,
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  color: AppColors.surface,
                  child: const Icon(Icons.person, size: 80),
                ),
              ),

              // Gradiente oscuro en la parte inferior
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 150,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withAlpha(200)],
                    ),
                  ),
                ),
              ),

              // Información del host
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${widget.host.name}, ${widget.host.age}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '€${widget.host.pricePerHour.toStringAsFixed(0)}/h',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.host.city,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Botón de favorito
              Positioned(
                bottom: 16,
                right: 16,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: _isFavorite
                        ? const Icon(Icons.favorite)
                        : const Icon(Icons.favorite_border),
                    color: _isFavorite ? AppColors.error : AppColors.primary,
                    onPressed: _isLoading ? null : _toggleFavorite,
                  ),
                ),
              ),

              // Rating
              Positioned(
                top: 16,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star,
                        color: AppColors.warning,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        widget.host.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Card pequeña para el grid
class _SmallHostCard extends StatefulWidget {
  final HostModel host;

  const _SmallHostCard({required this.host});

  @override
  State<_SmallHostCard> createState() => _SmallHostCardState();
}

class _SmallHostCardState extends State<_SmallHostCard> {
  bool _isFavorite = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkFavorite();
  }

  Future<void> _checkFavorite() async {
    final authProvider = context.read<AuthProvider>();
    final favoriteProvider = context.read<FavoriteProvider>();
    
    if (authProvider.currentUser != null) {
      final isFav = favoriteProvider.isFavoriteLocal(widget.host.id);
      if (mounted) {
        setState(() {
          _isFavorite = isFav;
        });
      }
    }
  }

  Future<void> _toggleFavorite() async {
    if (_isLoading) return;

    final authProvider = context.read<AuthProvider>();
    final favoriteProvider = context.read<FavoriteProvider>();

    if (authProvider.currentUser == null) return;

    setState(() => _isLoading = true);

    try {
      if (_isFavorite) {
        await favoriteProvider.removeFavorite(
          userId: authProvider.currentUser!.id,
          hostId: widget.host.id,
        );
        if (mounted) {
          setState(() {
            _isFavorite = false;
          });
        }
      } else {
        await favoriteProvider.addFavorite(
          userId: authProvider.currentUser!.id,
          hostId: widget.host.id,
        );
        if (mounted) {
          setState(() {
            _isFavorite = true;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => HostDetailScreen(host: widget.host),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen
            Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: widget.host.avatarUrl,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: AppColors.surface,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: AppColors.surface,
                    child: const Icon(Icons.person, size: 40),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star,
                          color: AppColors.warning,
                          size: 12,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          widget.host.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Botón de favorito
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: _isFavorite
                          ? const Icon(Icons.favorite)
                          : const Icon(Icons.favorite_border),
                      color: _isFavorite ? AppColors.error : AppColors.primary,
                      iconSize: 20,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: _isLoading ? null : _toggleFavorite,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '€${widget.host.pricePerHour.toStringAsFixed(0)}/h',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Info
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${widget.host.name}, ${widget.host.age}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.host.city,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
