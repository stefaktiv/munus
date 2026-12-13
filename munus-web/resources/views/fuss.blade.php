{{-- Fußzeile der Verwaltung: Stand der Anwendung und Hinweis auf Lizenz und Quelltext (AGPL). --}}
<div style="text-align: center; font-size: .8rem; opacity: .7; padding: 1rem 0;">
    Munus · Stand {{ trim((string) @file_get_contents(base_path('version.txt'))) ?: 'Entwicklung' }}
    @unless (app()->isProduction())
        · Umgebung {{ app()->environment() }}
    @endunless
    <br>
    Freie Software unter der
    <a href="https://www.gnu.org/licenses/agpl-3.0.html" style="text-decoration: underline;">GNU Affero General Public License 3.0</a>
    · <a href="{{ config('munus.quelltext') }}" style="text-decoration: underline;">Quelltext</a>
</div>
