import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../ui/core/theme/coople_theme.dart';
import '../view_models/encounter_view_model.dart';

class BleHandshakeScreen extends StatelessWidget {
  const BleHandshakeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EncounterViewModel>();
    final isWithinThreshold = vm.distanceMeters <= 3.0;

    final meetTitle = vm.activeMeet?.title ?? 'Peer Table Rendezvous';
    final formatLabel = vm.activeMeet?.formatLabel ?? '1 on 1 Meet';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, size: 22),
          onPressed: () => vm.goToHome(),
          tooltip: 'Return to Meets',
        ),
        title: Image.asset('assets/images/coople_logo.png', height: 26),
        actions: [
          IconButton(
            icon: Icon(vm.isOpticalFallback ? Icons.bluetooth_rounded : Icons.qr_code_rounded, size: 20),
            onPressed: () => vm.toggleOpticalFallback(),
            tooltip: vm.isOpticalFallback ? 'Switch to BLE' : 'Use Optical QR/PIN',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: CoopleTheme.pink.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: CoopleTheme.pink.withOpacity(0.3)),
                    ),
                    child: const Text(
                      'TIER 2: BLE CLUSTER RADAR',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: CoopleTheme.pink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: CoopleTheme.purple.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      formatLabel,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFC084FC),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Text(
                'Searching for Table Quorum',
                style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white),
              ),
              const SizedBox(height: 2),
              Text(
                'Meet: "$meetTitle"',
                style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: CoopleTheme.pink),
              ),
              const SizedBox(height: 2),
              Text(
                'Sub-3 meter distance required (Sustained RSSI ≥ -68 dBm)',
                style: GoogleFonts.plusJakartaSans(fontSize: 11, color: CoopleTheme.textMuted),
              ),

              const SizedBox(height: 20),

              // Radar Display OR Optical Fallback
              Expanded(
                child: vm.isOpticalFallback
                    ? _buildOpticalFallback(context, vm)
                    : _buildRadarScanner(context, vm, isWithinThreshold),
              ),

              const SizedBox(height: 16),

              // Interactive Distance Slider
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: CoopleTheme.bgCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Estimated Physical Distance:',
                          style: TextStyle(fontSize: 12, color: CoopleTheme.textSecondary),
                        ),
                        Text(
                          '${vm.distanceMeters.toStringAsFixed(1)} meters',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: isWithinThreshold ? CoopleTheme.emerald : CoopleTheme.amber,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Mutual Received Signal (RSSI):',
                          style: TextStyle(fontSize: 12, color: CoopleTheme.textSecondary),
                        ),
                        Text(
                          '${vm.rssi} dBm',
                          style: const TextStyle(
                            fontSize: 13,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: vm.distanceMeters,
                      min: 0.8,
                      max: 12.0,
                      activeColor: isWithinThreshold ? CoopleTheme.emerald : CoopleTheme.pink,
                      inactiveColor: Colors.white12,
                      onChanged: (val) => vm.updateProximityDistance(val),
                    ),
                    Text(
                      'Drag slider to simulate walking to the same table (≤ 3.0m)',
                      style: TextStyle(fontSize: 11, color: CoopleTheme.textDim),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              if (isWithinThreshold) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: CoopleTheme.emerald.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: CoopleTheme.emerald.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded, color: CoopleTheme.emerald, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Physical Proximity Verified!',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: CoopleTheme.emerald),
                            ),
                            Text(
                              'Locking handshake: ${(vm.handshakeProgress * 100).toInt()}%',
                              style: TextStyle(fontSize: 11, color: CoopleTheme.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadarScanner(BuildContext context, EncounterViewModel vm, bool isWithinThreshold) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Concentric radar rings
        Container(
          width: 260,
          height: 260,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: CoopleTheme.purple.withOpacity(0.15), width: 1.5),
          ),
        ),
        Container(
          width: 180,
          height: 180,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: CoopleTheme.purple.withOpacity(0.25), width: 1.5),
          ),
        ),
        Container(
          width: 110,
          height: 110,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isWithinThreshold ? CoopleTheme.emerald.withOpacity(0.6) : CoopleTheme.pink.withOpacity(0.4),
              width: 2,
            ),
          ),
        ),

        // Center My Avatar
        Container(
          width: 54,
          height: 54,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: CoopleTheme.brandGradient,
            boxShadow: [
              BoxShadow(
                color: CoopleTheme.pink,
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Center(
            child: Icon(Icons.bluetooth_searching_rounded, color: Colors.white, size: 24),
          ),
        ),

        // Peer Node
        if (isWithinThreshold)
          Positioned(
            top: 70,
            right: 70,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: CoopleTheme.cyan.withOpacity(0.25),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: CoopleTheme.cyan),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.person_rounded, size: 14, color: CoopleTheme.cyan),
                  const SizedBox(width: 4),
                  Text(
                    '${vm.peerName} (≤ 3m)',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildOpticalFallback(BuildContext context, EncounterViewModel vm) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: CoopleTheme.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: CoopleTheme.amber.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: CoopleTheme.amber.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'OPTICAL TABLE FALLBACK',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: CoopleTheme.amber),
            ),
          ),
          const SizedBox(height: 14),

          // Simulated QR box
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Icon(Icons.qr_code_2_rounded, size: 120, color: Colors.black),
            ),
          ),
          const SizedBox(height: 12),

          Text(
            'Mutual 4-Digit Table PIN:',
            style: TextStyle(fontSize: 12, color: CoopleTheme.textMuted),
          ),
          const SizedBox(height: 4),
          Text(
            vm.opticalPin,
            style: GoogleFonts.outfit(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: 6,
              color: CoopleTheme.amber,
            ),
          ),

          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => vm.confirmOpticalPin(),
            style: ElevatedButton.styleFrom(
              backgroundColor: CoopleTheme.amber,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Table Confirmed PIN →', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
