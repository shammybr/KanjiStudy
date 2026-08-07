import 'package:flutter/services.dart' show rootBundle;
import 'package:xml/xml.dart';

class KanjiData {
  final List<String> strokes;
  final double width;
  final double height;

  KanjiData({required this.strokes, required this.width, required this.height});
}

class KanjiParser {
  Future<KanjiData> loadAndParseKanji() async {
    final String svgString = await rootBundle.loadString('assets/Kana/12383.svg');
    final document = XmlDocument.parse(svgString);

    double svgWidth = 109.0;
    double svgHeight = 109.0;
    
    final svgElement = document.findAllElements('svg').firstOrNull;
    final viewBox = svgElement?.getAttribute('viewBox');
    
    if (viewBox != null) {
      final parts = viewBox.split(RegExp(r'\s+'));
      if (parts.length >= 4) {
        svgWidth = double.tryParse(parts[2]) ?? 109.0;
        svgHeight = double.tryParse(parts[3]) ?? 109.0;
      }
    }
  
    final paths = document.findAllElements('path');
    List<String> strokeData = [];
    
    for (var path in paths) {
      // FILTER: Only grab paths that have a 'pathLength' attribute.
      // This ignores the 4 contour shapes at the top of the file.
      if (path.getAttribute('pathLength') != null) {
        
        String? d = path.getAttribute('d');
        if (d != null && d.trim().isNotEmpty) {
          d = d.trim();
          
          // Inject missing 'L' commands for the path_drawing parser
          if (d.toUpperCase().startsWith('M') && !d.contains(RegExp(r'[A-K|N-Z|a-k|n-z]'))) {
            List<String> coordinates = d.split(RegExp(r'\s+'));
            if (coordinates.length > 2) {
              String fixedD = "${coordinates[0]} ${coordinates[1]}"; 
              for (int i = 2; i < coordinates.length; i++) {
                fixedD += " L ${coordinates[i]}"; 
              }
              d = fixedD;
            }
          }
          
          strokeData.add(d);
        }
      }
    }


    return KanjiData(strokes: strokeData, width: svgWidth, height: svgHeight);
  }
}