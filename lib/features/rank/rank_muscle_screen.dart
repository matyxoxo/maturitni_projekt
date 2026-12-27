import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import 'rank_body.dart';
import 'rank_engine.dart';
import 'rank_model.dart';
import 'rank_repository.dart';
import 'rank_widgets.dart';

/// Detail jednoho podsvalu – seznam cviků s rankem.
class RankMuscleScreen extends ConsumerWidget {
  const RankMuscleScreen({
    super.key,
    required this.groupName,
    required this.muscleName,
  });

  final String groupName;
  final String muscleName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(rankReportProvider);

    return Scaffold(
      appBar: AppBar(title: Text(muscleName)),
      body: report.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Could not load $muscleName.\n$error',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                color: AppTheme.textMuted,
              ),
            ),
          ),
        ),
        data: (data) {
          final muscle = data.muscleByName(groupName, muscleName);
          if (muscle == null) {
            return const _EmptyMuscle();
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
            children: [
              _MuscleHeader(groupName: groupName, muscle: muscle),
              const SizedBox(height: 20),
              if (muscle.exercises.isEmpty)
                const _EmptyMuscle()
              else ...[
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Exercises',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ),
                    Text(
                      '${muscle.exercises.length}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (final exercise in muscle.exercises) ...[
                  _ExerciseCard(exercise: exercise),
                  const SizedBox(height: 10),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

class _MuscleHeader extends StatelessWidget {
  const _MuscleHeader({required this.groupName, required this.muscle});

  final String groupName;
  final RankMuscle muscle;

  @override
  Widget build(BuildContext context) {
    final rank = muscle.rank;
    final color = rank?.tier.color ?? AppTheme.outline;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: AppTheme.heroGradient,
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              MuscleBodyBadge(
                group: groupName,
                muscle: muscle.name,
                color: rank == null ? null : color,
                size: 84,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      muscle.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      rank?.label ?? 'No rank yet',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
              RankBadge(rank: rank, size: 84),
            ],
          ),
          if (rank != null) ...[
            const SizedBox(height: 16),
            RankProgressBar(rank: rank),
          ],
        ],
      ),
    );
  }
}

/// Jeden cvik: zavřený řádek, po klepnutí se rozbalí detail ranku.
class _ExerciseCard extends StatefulWidget {
  const _ExerciseCard({required this.exercise});

  final RankedExercise exercise;

  @override
  State<_ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends State<_ExerciseCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;
    final rank = exercise.rank;
    final color = rank.tier.color;
    final nextWeight = exercise.nextSetWeightKg;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _open
              ? color.withValues(alpha: 0.5)
              : Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  RankBadge(rank: rank, size: 46),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exercise.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          rank.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: _open ? 0.25 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: !_open
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RankProgressBar(rank: rank),
                        const SizedBox(height: 16),
                        _DetailLine(
                          label: 'Best set',
                          value:
                              '${formatRankKg(exercise.bestWeightKg)} kg × ${exercise.bestReps}',
                        ),
                        _DetailLine(
                          label: 'Based on 1RM',
                          value: '${formatRankKg(exercise.e1rmKg)} kg',
                        ),
                        if (nextWeight != null) ...[
                          _DetailLine(
                            label: 'Set for next rank',
                            value:
                                '${formatRankKg(nextWeight)} kg × ${exercise.bestReps}',
                          ),
                          _DetailLine(
                            label: 'Next rank',
                            value: exercise.nextRankLabel ?? '',
                            valueColor: color,
                          ),
                        ] else
                          const _DetailLine(
                            label: 'Next rank',
                            value: 'Highest rank reached',
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyMuscle extends StatelessWidget {
  const _EmptyMuscle();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.surface,
              border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
            ),
            child: const Icon(
              Icons.fitness_center_rounded,
              size: 26,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No ranked sets yet',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'Log a ranked exercise for this muscle and its rank will appear '
            'right after you finish the workout.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
