import 'package:ecostay/models/gestion_usuario.dart';
import 'package:ecostay/models/prestador_servicio.dart';
import 'package:ecostay/pantallas/anf_home.dart';
import 'package:ecostay/pantallas/anf_publicaciones.dart';
import 'package:ecostay/pantallas/anf_reservas.dart';
import 'package:ecostay/pantallas/anf_perfil.dart';
import 'package:ecostay/pantallas/pag_inicio.dart';
import 'package:ecostay/widgets/reserva_viaj_reportar.dart';
import 'package:flutter/material.dart';
import 'package:ecostay/models/gestion_publicacion.dart';
import 'package:ecostay/models/publicacion.dart';
import 'package:ecostay/pantallas/estilo.dart';

class PantallaPubReserv extends StatefulWidget {
  final Publicacion publicacion;
  final PrestadorServicio prestador;

  const PantallaPubReserv({super.key, required this.publicacion, required this.prestador});

  @override
  State<PantallaPubReserv> createState() => _PantallaPubReservState();
}

class _PantallaPubReservState extends State<PantallaPubReserv> {
  bool _cargandoCalificaciones = true;
  final GestionUsuario _gestionUsuario = GestionUsuario();
  List<dynamic> _calificaciones = [];

  @override
  void initState() {
    super.initState();
    _cargarResenas();
  }

  Future<void> _cargarResenas() async {
    try {
      final gestionCalificacion = GestionCalificacion();
      final lista = await gestionCalificacion.obtenerCalificaciones(widget.publicacion.id);
      if (mounted) {
        setState(() {
          _calificaciones = lista;
          _cargandoCalificaciones = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _cargandoCalificaciones = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar reseñas: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _logout() async {
    try {
      await _gestionUsuario.cerrarSesion();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sesión cerrada con éxito')),
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const PantallaInicio()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cerrar sesión: $e')),
        );
      }
    }
  }

  void _abrirDialogoReportar({String? calificacionId, String? autorCalificacionId}) {
    showDialog(
      context: context,
      builder: (context) => DialogoReportar(
        reservaActual: null,
        publicacionId: widget.publicacion.id,
        viajeroId: widget.prestador.id,
        calificacionId: calificacionId,
        autorCalificacionId: autorCalificacionId,
        onReporteEnviado: () {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reporte enviado correctamente.')));
        },
      ),
    );
  }

  List<Widget> _buildNavItems(BuildContext context, {bool isVertical = false}) {
    final double fontSize = isVertical ? 18 : 22;
    return [
      TextButton.icon(
        onPressed: () {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomeAnfitrion(prestador: widget.prestador)));
        }, 
        icon: Icon(Icons.dns, color: const Color(0xFF216A44), size: isVertical ? 24 : 28),
        label: Text('Dashboard', style: TextStyle(color: const Color(0xFF216A44), fontSize: fontSize)),
      ),
      TextButton.icon(
        onPressed: () {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => PantallaPublicaciones(prestador: widget.prestador)));
        }, 
        icon: Icon(Icons.upload, color: const Color(0xFF216A44), size: isVertical ? 24 : 28),
        label: Text('Publicaciones', style: TextStyle(color: const Color(0xFF216A44), fontSize: fontSize)),
      ),
      TextButton.icon(
        onPressed: () {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => PantallaReservasH(prestador: widget.prestador)));
        },
        icon: Icon(Icons.send_outlined, color: const Color(0xFF216A44), size: isVertical ? 24 : 28),
        label: Text('Reservas', style: TextStyle(color: const Color(0xFF216A44), fontSize: fontSize)),
      ),
      TextButton.icon(
        onPressed: () {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => PerfilAnfitrion(prestador: widget.prestador)));
        }, 
        icon: Icon(Icons.person_outline, color: const Color(0xFF216A44), size: isVertical ? 24 : 28),
        label: Text('Perfil', style: TextStyle(color: const Color(0xFF216A44), fontSize: fontSize)),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    double anchoPantalla = MediaQuery.of(context).size.width;
    bool esDesktop = anchoPantalla > 950;

    return Scaffold(
      backgroundColor: ColorPalette.bg,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        toolbarHeight: esDesktop ? 90 : 70,
        centerTitle: esDesktop ? true : false,
        leadingWidth: esDesktop ? 120 : null,
        leading: esDesktop
            ? Padding(
                padding: const EdgeInsets.only(left: 40.0),
                child: Image.asset('assets/images/logo.jpg', fit: BoxFit.contain),
              )
            : null,
        title: esDesktop
            ? ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200, minWidth: 200),
                  child: SearchBar(
                    hintText: 'Buscar por título...',
                    hintStyle: WidgetStateProperty.all(const TextStyle(color: Color(0xFF526F75))),
                    leading: const Icon(Icons.search, color: Color(0xFF526F75)),
                    backgroundColor: WidgetStateProperty.all(ColorPalette.bg),
                    elevation: const WidgetStatePropertyAll(0),
                  ),
              )
            : Text(widget.publicacion.titulo, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: esDesktop ? 20.0 : 10.0),
            child: Tooltip(message: 'Cerrar sesión', preferBelow: true, verticalOffset: 25,
              textStyle: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
              decoration: BoxDecoration(color: const Color(0xFF216A44).withOpacity(0.95),
                borderRadius: BorderRadius.circular(8),),
              child: InkWell(
                onTap: _logout,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (esDesktop) ...[
                        Text(
                          widget.prestador.nombre,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: const TextStyle(fontSize: 20, color: Colors.black),
                        ),
                        const SizedBox(width: 10),
                      ],
                      CircleAvatar(
                        backgroundColor: const Color(0xFF216A44),
                        backgroundImage: (widget.prestador.imagenUrl != null && widget.prestador.imagenUrl!.isNotEmpty)
                            ? NetworkImage(widget.prestador.imagenUrl!)
                            : null,
                        child: (widget.prestador.imagenUrl == null || widget.prestador.imagenUrl!.isEmpty)
                            ? const Icon(Icons.person, color: Colors.white)
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: !esDesktop
          ? Drawer(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  UserAccountsDrawerHeader(
                    decoration: const BoxDecoration(color: Color(0xFF216A44)),
                    accountName: Text(widget.prestador.nombre),
                    accountEmail: Text(widget.prestador.email),
                    currentAccountPicture: CircleAvatar(
                      backgroundImage: (widget.prestador.imagenUrl != null && widget.prestador.imagenUrl!.isNotEmpty)
                          ? NetworkImage(widget.prestador.imagenUrl!)
                          : null,
                      child: (widget.prestador.imagenUrl == null || widget.prestador.imagenUrl!.isEmpty)
                          ? const Icon(Icons.person, size: 40)
                          : null,
                    ),
                  ),
                  ..._buildNavItems(context, isVertical: true),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red)),
                    onTap: _logout,
                  )
                ],
              ),
            )
          : null,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final anchoMaximo = constraints.maxWidth;
          final usarLayoutMovil = anchoMaximo < 950;
          final isMobile = anchoMaximo < 768;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (esDesktop)
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: _buildNavItems(context),
                  ),
                ),

              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: usarLayoutMovil ? 16 : (anchoMaximo > 1300 ? 120 : 40),
                    vertical: 20,
                  ),
                  child: Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 1240),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            usarLayoutMovil
                                ? _buildVerticalLayout(isMobile)
                                : _buildHorizontalLayout(),

                            const SizedBox(height: 30),
                            const Divider(color: Color(0xFFEBEBEB), thickness: 1.5),
                            const SizedBox(height: 15),

                            Text('Reseñas', style: TextStyle(fontSize: isMobile ? 22 : 30, fontFamily: 'Idiqlat', color: Colors.black, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 15),
                            _buildResenasSection(isMobile),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Vista en FILA para Escritorios/Tablets grandes
  Widget _buildHorizontalLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            width: 320, height: 250,
            child: _buildMainImage(),
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderActions(fontSize: 32),
              const SizedBox(height: 20),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                childAspectRatio: 2.5,
                children: _buildGridDetails(fontSize: 25),
              ),
              const SizedBox(height: 20),
              const Text('Descripción', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)),
              const SizedBox(height: 8),
              Text(widget.publicacion.descripcion, style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.5)),
            ],
          ),
        )
      ],
    );
  }

  // Vista en COLUMNA para Teléfonos o pantallas chicas
  Widget _buildVerticalLayout(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            width: double.infinity, height: 220,
            child: _buildMainImage(),
          ),
        ),
        const SizedBox(height: 16),
        _buildHeaderActions(fontSize: isMobile ? 24 : 32),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: isMobile ? 1 : 2,
          childAspectRatio: isMobile ? 5 : 4,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: _buildGridDetails(fontSize: isMobile ? 16 : 20),
        ),
        const SizedBox(height: 20),
        const Text('Descripción', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)),
        const SizedBox(height: 8),
        Text(widget.publicacion.descripcion, style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.5)),
      ],
    );
  }

  Widget _buildMainImage() {
    return widget.publicacion.imagenUrl != null && widget.publicacion.imagenUrl!.isNotEmpty
        ? Image.network(
            widget.publicacion.imagenUrl!,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey[300], child: const Icon(Icons.image, size: 50)),
          )
        : Container(color: Colors.grey[300], child: const Icon(Icons.image, size: 50));
  }

  // Sin botón de reporte a nivel de publicación (vista del propio anfitrión); solo el título
  Widget _buildHeaderActions({required double fontSize}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.publicacion.titulo,
          style: TextStyle(fontFamily: 'Idiqlat', fontSize: fontSize, fontWeight: FontWeight.w800),
          overflow: TextOverflow.ellipsis, maxLines: 2,
        ),
        const SizedBox(height: 8),
        _buildTransporteBadge(),
      ],
    );
  }

  Widget _buildTransporteBadge({double fontSize = 14, double iconSize = 16}) {
    final bool disponible = widget.publicacion.disponibilidadtransporte;
    final Color colorPrincipal = disponible ? const Color(0xFF216A44) : Colors.grey.shade500;
    final Color colorFondo = disponible ? const Color(0xFFE2ECE7) : Colors.grey.shade100;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colorFondo,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorPrincipal.withOpacity(0.4), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            disponible ? Icons.directions_bus : Icons.directions_bus_filled_outlined,
            color: colorPrincipal,
            size: iconSize,
          ),
          const SizedBox(width: 6),
          Text(
            disponible ? 'Transporte incluido' : 'Sin transporte',
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: colorPrincipal,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildGridDetails({required double fontSize}) {
    return [
      _infoTile('Lugar: ${widget.publicacion.ubicacion}', fontSize),
      _infoTile('Estilo: ${widget.publicacion.estilo}', fontSize),
      _infoTile('Anfitrión: ${widget.publicacion.nombreAnfitrion}', fontSize),
      Row(
        children: [
          Icon(Icons.star, color: Colors.amber, size: fontSize + 2),
          const SizedBox(width: 6),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'Rating: ${widget.publicacion.calificacionPromedio.toStringAsFixed(1)}',
                style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold),
                maxLines: 1,
              ),
            ),
          ),
        ],
      ),
      _infoTile('Cupos: ${widget.publicacion.cuposActual} / ${widget.publicacion.cuposMax}', fontSize),
      _infoTile('Precio: \$${widget.publicacion.precio.toStringAsFixed(0)}', fontSize, color: const Color(0xFF216A44)),
    ];
  }

  Widget _infoTile(String text, double fontSize, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: TextStyle(fontSize: fontSize, color: color, fontWeight: color != null ? FontWeight.bold : FontWeight.normal),
          maxLines: 1,
        ),
      ),
    );
  }

  Widget _buildResenasSection(bool isMobile) {
    if (_cargandoCalificaciones) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF216A44)));
    }
    if (_calificaciones.isEmpty) {
      return Text('Esta publicación aún no tiene reseñas.', style: TextStyle(fontSize: isMobile ? 14 : 18, color: Colors.grey));
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _calificaciones.length,
      itemBuilder: (context, index) {
        final calificacion = _calificaciones[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFF9FBF7), borderRadius: BorderRadius.circular(14)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.account_circle, color: Color(0xFF216A44), size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(calificacion.nombreUsuario, style: TextStyle(fontSize: isMobile ? 15 : 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(calificacion.comentario, style: TextStyle(fontSize: isMobile ? 14 : 16, color: Colors.black87)),
                      const SizedBox(height: 6),
                      Row(
                        children: List.generate(5, (starIndex) {
                          return Icon(starIndex < calificacion.puntaje ? Icons.star : Icons.star_border, color: Colors.amber, size: 16);
                        }),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.flag_outlined, color: Colors.redAccent, size: 20),
                  tooltip: 'Reportar Comentario',
                  onPressed: () => _abrirDialogoReportar(calificacionId: calificacion.id, autorCalificacionId: calificacion.usuarioId),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}