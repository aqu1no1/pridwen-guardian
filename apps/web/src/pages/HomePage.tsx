import { AppHeader } from '@components/AppHeader';

/**
 * Página inicial provisória, exibida até o painel ficar pronto.
 *
 * Não mostra métricas nem escores, porque ainda não existe um modelo treinado.
 *
 * @example
 * <HomePage />
 */
export function HomePage() {
	return (
		<>
			<AppHeader />
			<main className="mx-auto max-w-5xl px-6 py-8">
				<h1 className="text-h1">Análises de transações</h1>
				<p className="text-body mt-2 text-ink-muted">
					O escore de risco apoia a revisão humana. Ele não é prova de
					fraude e não bloqueia pagamentos.
				</p>
				<section className="mt-6 rounded-md border border-line bg-surface-raised p-6">
					<h2 className="text-h2">Em construção</h2>
					<p className="text-body mt-2">
						O modelo ainda não foi treinado. O painel e o simulador
						entram nas próximas versões.
					</p>
				</section>
			</main>
		</>
	);
}
