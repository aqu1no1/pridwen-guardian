import markUrl from '@assets/pridwen-guardian-mark.png';

/**
 * Barra superior com o escudo e o nome do produto.
 *
 * O escudo é decorativo: o nome ao lado já identifica o produto para leitores de tela.
 *
 * @example
 * <AppHeader />
 */
export function AppHeader() {
	return (
		<header className="bg-navy">
			<div className="mx-auto flex max-w-5xl items-center gap-3 px-6 py-4">
				<img src={markUrl} alt="" width={40} height={40} />
				<span className="text-h2 text-white">Pridwen Guardian</span>
			</div>
		</header>
	);
}
