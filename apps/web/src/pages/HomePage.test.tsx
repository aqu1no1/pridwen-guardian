import { HomePage } from '@pages/HomePage';
import { render, screen } from '@testing-library/react';

describe('HomePage', () => {
	it('states that the score is not proof of fraud', () => {
		render(<HomePage />);

		expect(
			screen.getByRole('heading', {
				level: 1,
				name: 'Análises de transações',
			}),
		).toBeTruthy();
		expect(screen.getByText(/não é prova de fraude/)).toBeTruthy();
	});
});
