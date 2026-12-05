import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/project/controllers/project_controller.dart';
import 'package:projectchat/features/project/models/project_model.dart';

class CreateTaskProjectDropdown extends StatelessWidget {
  final ProjectController projectController;
  final dynamic selectedProjectId;
  final ValueChanged<dynamic> onChanged;

  const CreateTaskProjectDropdown({
    super.key,
    required this.projectController,
    required this.selectedProjectId,
    required this.onChanged,
  });

  Color _dotColor(ProjectModel p) {
    try {
      return Color(int.parse(p.colorHex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return colorForName(p.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AnimatedBuilder(
      animation: projectController,
      builder: (context, _) {
        final projects = projectController.projects;
        return DropdownButtonFormField<dynamic>(
          initialValue: selectedProjectId,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Project *',
            prefixIcon: Icon(Icons.folder_outlined),
          ),
          selectedItemBuilder: (BuildContext context) {
            return projects.map<Widget>((ProjectModel p) {
              return Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _dotColor(p),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      p.name,
                      style: TextStyle(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              );
            }).toList();
          },
          items: projects.map((ProjectModel p) {
            return DropdownMenuItem<dynamic>(
              value: p.id,
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _dotColor(p),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      p.name,
                      style: TextStyle(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          validator: (val) {
            if (val == null) return 'Please select a project';
            return null;
          },
          onChanged: onChanged,
        );
      },
    );
  }
}
