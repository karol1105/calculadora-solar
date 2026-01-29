import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SolarCalculatorPage extends StatefulWidget {
  const SolarCalculatorPage({super.key});

  @override
  State<SolarCalculatorPage> createState() => _SolarCalculatorPageState();
}

class _SolarCalculatorPageState extends State<SolarCalculatorPage> {
  final TextEditingController _consumoController = TextEditingController();
  Map<String, dynamic>? _resultados;
  bool _mostrarProceso = false;

  void _calcularSistema() {
    final consumoMes = double.tryParse(_consumoController.text);
    
    if (consumoMes == null || consumoMes <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor ingrese un consumo válido'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Constantes del sistema
    const double hspPasto = 3.9;
    const double potenciaPanel = 0.55; // kW (550W)
    const double costoKwh = 926; // COP
    const double costoPorPanel = 2100000; // COP
    const double areaPorPanel = 2.6; // m² aproximado

    // Cálculos
    final consumoDiario = consumoMes / 30;
    final potenciaNecesaria = consumoDiario / hspPasto;
    final numeroPanelesExacto = potenciaNecesaria / potenciaPanel;
    final numeroPaneles = numeroPanelesExacto.ceil();
    final ahorroMensual = consumoMes * costoKwh;
    final ahorroAnual = ahorroMensual * 12;
    final costoInstalacion = numeroPaneles * costoPorPanel;
    final retornoInversion = costoInstalacion / ahorroAnual;
    final areaNecesaria = numeroPaneles * areaPorPanel;

    setState(() {
      _resultados = {
        'consumoDiario': consumoDiario,
        'hsp': hspPasto,
        'potenciaNecesaria': potenciaNecesaria,
        'numeroPanelesExacto': numeroPanelesExacto,
        'numeroPaneles': numeroPaneles,
        'ahorroMensual': ahorroMensual,
        'ahorroAnual': ahorroAnual,
        'costoInstalacion': costoInstalacion,
        'retornoInversion': retornoInversion,
        'areaNecesaria': areaNecesaria,
      };
      _mostrarProceso = true;
    });
  }

  String _formatCurrency(double value) {
    final formatter = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    );
    return formatter.format(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.shade50,
              Colors.orange.shade50,
              Colors.yellow.shade50,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Header
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.yellow.shade400, Colors.orange.shade500],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.withValues(alpha: 0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.wb_sunny, size: 48, color: Colors.white),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Calculadora Solar\nFotovoltaica',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Descubre cuánto puedes ahorrar con energía solar',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
                const SizedBox(height: 32),

                // Input Card
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(1),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Consumo Mensual Promedio (kWh)',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _consumoController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: 'Ej: 4125',
                            prefixIcon: const Icon(Icons.electric_bolt, color: Colors.orange),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.grey, width: 0),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(0),
                              borderSide: const BorderSide(color: Color.fromARGB(255, 8, 14, 16), width: 0),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _calcularSistema,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange.shade500,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(0),
                              ),
                              elevation: 4,
                            ),
                            child: const Text(
                              'Calcular',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Proceso de Cálculo
                if (_mostrarProceso && _resultados != null) ...[
                  const SizedBox(height: 24),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.trending_up, color: Colors.blue),
                              SizedBox(width: 8),
                              Text(
                                'Proceso de Cálculo',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildProcesoItem(
                            '1️⃣ Consumo Diario',
                            '${_consumoController.text} kWh ÷ 30 días = ${_resultados!['consumoDiario'].toStringAsFixed(2)} kWh/día',
                            Colors.blue,
                          ),
                          _buildProcesoItem(
                            '2️⃣ Irradiación Solar (HSP)',
                            'HSP en Pasto, Nariño: ${_resultados!['hsp']} horas\nHoras Solar Pico: tiempo equivalente de sol a 1000 W/m²',
                            Colors.yellow.shade700,
                          ),
                          _buildProcesoItem(
                            '3️⃣ Potencia del Sistema',
                            'Potencia = ${_resultados!['consumoDiario'].toStringAsFixed(2)} kWh/día ÷ ${_resultados!['hsp']} HSP = ${_resultados!['potenciaNecesaria'].toStringAsFixed(2)} kW',
                            Colors.orange,
                          ),
                          _buildProcesoItem(
                            '4️⃣ Número de Paneles',
                            'N° Paneles = ${_resultados!['potenciaNecesaria'].toStringAsFixed(2)} kW ÷ 0.55 kW/panel = ${_resultados!['numeroPanelesExacto'].toStringAsFixed(2)}\nSe requieren ${_resultados!['numeroPaneles']} paneles de 550W',
                            Colors.green,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Resultados Principales
                  const SizedBox(height: 24),
                  _buildResultCard(
                    'Potencia del Sistema',
                    '${_resultados!['potenciaNecesaria'].toStringAsFixed(2)} kW',
                    '',
                    Icons.flash_on,
                    [Colors.orange.shade500, Colors.red.shade500],
                  ),
                  _buildResultCard(
                    'Paneles Necesarios',
                    '${_resultados!['numeroPaneles']}',
                    'paneles de 550W',
                    Icons.grid_3x3,
                    [Colors.blue.shade500, Colors.cyan.shade500],
                  ),
                  _buildResultCard(
                    'Ahorro Mensual',
                    _formatCurrency(_resultados!['ahorroMensual']),
                    'Ahorro anual: ${_formatCurrency(_resultados!['ahorroAnual'])}',
                    Icons.attach_money,
                    [Colors.green.shade500, const Color(0xFF10B981)],
                  ),
                  _buildResultCard(
                    'Inversión Total',
                    _formatCurrency(_resultados!['costoInstalacion']),
                    '${_formatCurrency(2100000)} por panel',
                    Icons.account_balance_wallet,
                    [Colors.purple.shade500, Colors.pink.shade500],
                  ),
                  _buildResultCard(
                    'Retorno de Inversión',
                    '${_resultados!['retornoInversion'].toStringAsFixed(1)} años',
                    '',
                    Icons.calendar_today,
                    [Colors.yellow.shade600, Colors.orange.shade500],
                  ),
                  _buildResultCard(
                    'Área Necesaria',
                    '${_resultados!['areaNecesaria'].toStringAsFixed(1)} m²',
                    'Espacio requerido para instalación',
                    Icons.square_foot,
                    [Colors.teal.shade500, Colors.blue.shade500],
                  ),

                  // Footer Info
                  const SizedBox(height: 24),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text(
                            '🌱 Con este sistema solar, contribuyes a un futuro más sostenible',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: Colors.black54),
                          ),
                          SizedBox(height: 8),
                          
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProcesoItem(String title, String content, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(color: color, width: 4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color.withValues(alpha: 0.8),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(
    String title,
    String value,
    String subtitle,
    IconData icon,
    List<Color> gradientColors,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _consumoController.dispose();
    super.dispose();
  }
}