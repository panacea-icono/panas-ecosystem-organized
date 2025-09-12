<?php
/**
 * Front Page Template for Kuchiuyas
 */
if (!defined('ABSPATH')) { exit; }
get_header();
?>

<main id="primary" class="site-main">
  <section class="ku-hero">
    <div class="ku-container">
      <h1>Kuchiuyas — Salud, IA y Comunidad Web3</h1>
      <p>Atendemos en español e inglés. Consulta médica asistida por IA, comunidad en Telegram y coordinación vía Discord. Integramos pagos y automatizaciones con GitHub, Docker y Hugging Face.</p>
      <div class="ku-cta">
        <?php echo ku_do_shortcode('[kuchiuyas_telegram_button text="Hablar en Telegram"]'); ?>
        <?php echo ku_do_shortcode('[kuchiuyas_discord_button text="Unirme a Discord"]'); ?>
      </div>
      <p class="ku-muted" style="margin-top:8px;">Cumplimos prácticas recomendadas de Hostinger: tema ligero, assets mínimos, endpoints REST y cache amigable.</p>
    </div>
  </section>

  <section class="ku-section">
    <div class="ku-container">
      <div class="ku-grid">
        <div class="ku-card">
          <h2>Consultas Médicas Asistidas por IA</h2>
          <p>Realiza consultas seguras desde Telegram. Nuestro bot verifica tu saldo de tokens y activa una sesión guiada por IA. Configura tu modelo de IA (Hugging Face u otros) desde el panel.</p>
        </div>
        <div class="ku-card">
          <h2>Integraciones en Tiempo Real</h2>
          <p>Webhooks para Telegram y Discord, endpoints REST y soporte para despliegues en Hostinger. Opcionalmente, integra pipelines de GitHub y contenedores Docker/Heroku.</p>
        </div>
      </div>
    </div>
  </section>

  <section class="ku-section">
    <div class="ku-container">
      <div class="ku-card">
        <h2>Comienza Ahora</h2>
        <p>Conecta tus cuentas, define un secreto de webhook y ajusta la IA. Puedes insertar estos botones en cualquier página usando shortcodes:</p>
        <pre style="background:#0f172a;color:#e5e7eb;padding:12px;border-radius:10px;overflow:auto">[kuchiuyas_telegram_button]
[kuchiuyas_discord_button]</pre>
      </div>
    </div>
  </section>

  <footer class="ku-footer">
    <div class="ku-container">© <?php echo date('Y'); ?> Kuchiuyas — Todos los derechos reservados.</div>
  </footer>
</main>

<?php get_footer(); ?>

