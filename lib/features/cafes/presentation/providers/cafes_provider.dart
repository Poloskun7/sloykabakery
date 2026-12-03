import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/cafe.dart';
import '../view_models/cafes_view_model.dart';

final cafesProvider = AsyncNotifierProvider<CafesViewModel, List<Cafe>>(
  CafesViewModel.new,
);
