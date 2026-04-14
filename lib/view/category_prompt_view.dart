import 'package:flutter/material.dart';

import '../custom/custom_colors.dart';

class CategoryPromptView extends StatefulWidget {
  const CategoryPromptView({super.key});

  @override
  State<CategoryPromptView> createState() => _CategoryPromptViewState();
}

class _CategoryPromptViewState extends State<CategoryPromptView> {
  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    final category = args['category'];
    final List prompts = args['prompts'];

    final filteredPrompts = prompts
        .where((p) => p['category_id'] == category['id'])
        .toList();

    return Scaffold(
      backgroundColor: CustomColors.colorBackgroundActivity,
      appBar: AppBar(title: Text(category['title']), backgroundColor: CustomColors.colorBackgroundActivity,),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView.builder(
            itemCount: filteredPrompts.length,
            itemBuilder: (context, index) {
              final item = filteredPrompts[index];
              final isLocked = index >= 5; // 🔥 0–4 free, 5+ locked

              return InkWell(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/promptDetail',
                    arguments: {'item': item, 'isLocked': isLocked},
                  );
                },
                child: Container(
                  margin: EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: CustomColors.colorBgCard,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['title'],
                              style: TextStyle(
                                fontSize: 14,
                                color: CustomColors.colorTextWhite,
                              ),
                            ),
                            Text(
                              (item!['prompt'] ?? '').substring(
                                    0,
                                    (item!['prompt'] ?? '').length > 30
                                        ? 30
                                        : (item!['prompt'] ?? '').length,
                                  ) +
                                  '...',
                              style: TextStyle(
                                fontSize: 12,
                                color: CustomColors.colorTextPrompt,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Image.asset('assets/next.png', height: 24),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
