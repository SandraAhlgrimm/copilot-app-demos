import { monthlyFlows, money, totalFor, transactions } from './ledger';

export function Dashboard() {
  const inflow = totalFor('Credit');
  const outflow = totalFor('Debit');

  return (
    <>
      <header className="topbar"><strong>Acme Bank</strong><span>Treasury workspace</span></header>
      <main>
        <div className="heading">
          <p className="eyebrow">OPERATING ACCOUNT · NOV 2026</p>
          <h1>Treasury overview</h1>
          <p>Monitor cash flow and recent activity for the operating account.</p>
        </div>
        <section className="metrics" aria-label="Monthly cash summary">
          <article><h2>Money in</h2><strong>{money(inflow)}</strong></article>
          <article><h2>Money out</h2><strong>{money(outflow)}</strong></article>
          <article><h2>Net movement</h2><strong>{money(inflow - outflow)}</strong></article>
        </section>
        <section className="panel" aria-labelledby="cash-flow">
          <h2 id="cash-flow">Six-month net cash flow</h2>
          <p>Monthly net movement in USD.</p>
          <ol className="chart" aria-label="Monthly net cash flow">
            {monthlyFlows.map(({ month, net, height }) => (
              <li key={month}>
                <span>{money(net)}</span>
                <div className="bar-track" aria-hidden="true">
                  <div className="bar" style={{ height: `${height}%` }} />
                </div>
                <span>{month}</span>
              </li>
            ))}
          </ol>
        </section>
        <section className="panel" aria-labelledby="activity">
          <h2 id="activity">Recent activity</h2>
          <div className="table-scroll">
            <table aria-labelledby="activity">
              <thead><tr><th scope="col">Date</th><th scope="col">Description</th><th scope="col">Type</th><th scope="col">Amount</th></tr></thead>
              <tbody>
                {transactions.map(({ id, date, payee, kind, amount }) => (
                  <tr key={id}><td>{date}</td><td>{payee}</td><td><span className="badge">{kind}</span></td><td>{money(amount)}</td></tr>
                ))}
              </tbody>
            </table>
          </div>
        </section>
      </main>
    </>
  );
}
