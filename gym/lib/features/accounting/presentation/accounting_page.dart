import 'package:cupertino_ui/cupertino_ui.dart';
import '../../../core/navigation/app_top_bar.dart';
import 'tabs/ledger_tab.dart';
import 'tabs/overview_tab.dart';
import 'tabs/payroll_tab.dart';
import 'tabs/reports_tab.dart';
import 'tabs/sales_tab.dart';
import 'tabs/treasury_tab.dart';
import 'widgets/accounting_widgets.dart';

enum _AccTab { overview, ledger, sales, payroll, treasury, reports }

/// صفحه‌ی حسابداری: خلاصه، سندها، فروش، حقوق، بانک و صندوق، گزارش و مالیات.
class AccountingPage extends StatefulWidget {
  const AccountingPage({super.key});

  @override
  State<AccountingPage> createState() => _AccountingPageState();
}

class _AccountingPageState extends State<AccountingPage> {
  _AccTab _tab = _AccTab.overview;

  static const _items = <(_AccTab, String)>[
    (_AccTab.overview, 'خلاصه'),
    (_AccTab.ledger, 'سندها'),
    (_AccTab.sales, 'فروش'),
    (_AccTab.payroll, 'حقوق'),
    (_AccTab.treasury, 'بانک و صندوق'),
    (_AccTab.reports, 'گزارش و مالیات'),
  ];

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: appTopBar(context, title: 'حسابداری'),
      child: Padding(
        // فاصله از نوار بالا؛ محتوای تب‌ها زیر نوار قرار نمی‌گیرد.
        padding: EdgeInsets.only(top: navBarInset(context)),
        child: Column(
          children: [
            const SizedBox(height: 8),
            ChoiceChips<_AccTab>(
              options: _items,
              selected: _tab,
              onChanged: (v) {
                if (v != null) setState(() => _tab = v);
              },
            ),
            const SizedBox(height: 8),
            Expanded(
              child: switch (_tab) {
                _AccTab.overview => const OverviewTab(),
                _AccTab.ledger => const LedgerTab(),
                _AccTab.sales => const SalesTab(),
                _AccTab.payroll => const PayrollTab(),
                _AccTab.treasury => const TreasuryTab(),
                _AccTab.reports => const ReportsTab(),
              },
            ),
          ],
        ),
      ),
    );
  }
}
