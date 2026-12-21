import { renderToStaticMarkup } from 'react-dom/server';
import { describe, expect, it } from 'vitest';
import { Dashboard } from './Dashboard';
import { monthlyFlows, totalFor } from './ledger';

describe('treasury dashboard', () => {
  it('reconciles the latest chart bar with the displayed activity totals', () => {
    const net = totalFor('Credit') - totalFor('Debit');
    expect(net).toBe(17_800);
    expect(monthlyFlows.at(-1)).toMatchObject({ month: 'Nov', net, height: 100 });
  });

  it('renders the cash summary, chart values, and recent activity', () => {
    const markup = renderToStaticMarkup(<Dashboard />);
    expect(markup).toContain('Treasury overview');
    expect(markup).toContain('Six-month net cash flow');
    expect(markup).toContain('$17,800');
    expect(markup).toContain('Northstar Logistics');
  });
});
