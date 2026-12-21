type TransactionKind = 'Credit' | 'Debit';

export const transactions: readonly {
  id: string;
  date: string;
  payee: string;
  kind: TransactionKind;
  amount: number;
}[] = [
  { id: 'TX-104', date: 'Nov 24', payee: 'Northstar Logistics', kind: 'Credit', amount: 24_800 },
  { id: 'TX-103', date: 'Nov 20', payee: 'Payroll batch', kind: 'Debit', amount: 11_250 },
  { id: 'TX-102', date: 'Nov 16', payee: 'Harbor Markets', kind: 'Credit', amount: 6_700 },
  { id: 'TX-101', date: 'Nov 08', payee: 'Equipment lease', kind: 'Debit', amount: 2_450 },
];

export function totalFor(kind: TransactionKind) {
  return transactions.reduce((total, transaction) =>
    transaction.kind === kind ? total + transaction.amount : total, 0);
}

const flowValues = [
  ['Jun', 10_400], ['Jul', 13_900], ['Aug', 9_750],
  ['Sep', 15_800], ['Oct', 12_500], ['Nov', totalFor('Credit') - totalFor('Debit')],
] as const;
const peak = Math.max(...flowValues.map(([, net]) => net));

export const monthlyFlows = flowValues.map(([month, net]) => ({ month, net, height: net / peak * 100 }));

export const money = new Intl.NumberFormat('en-US', {
  style: 'currency',
  currency: 'USD',
  maximumFractionDigits: 0,
}).format;
