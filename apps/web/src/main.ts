import { createApp } from 'vue';
import PrimeVue from 'primevue/config';
import Aura from '@primeuix/themes/aura';
import App from './App.vue';
import './assets/main.css';
import 'primeicons/primeicons.css';

createApp(App)
  .use(PrimeVue, {
    theme: {
      preset: Aura,
      options: { darkModeSelector: '.tutorm-dark' },
    },
  })
  .mount('#app');
