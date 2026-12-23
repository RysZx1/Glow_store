<script setup>
import { useForm, Head } from '@inertiajs/vue3';
import { Sparkles, Lock, User } from 'lucide-vue-next';

const form = useForm({
  username: '',
  password: '',
});

const submit = () => {
  form.post('/login', {
    onFinish: () => form.reset('password'),
  });
};
</script>

<template>
  <Head title="Login" />
  <div class="min-h-screen flex items-center justify-center bg-gradient-to-br from-rose-50 via-white to-slate-100 p-4">
    <div class="w-full max-w-md bg-white rounded-2xl shadow-lg border border-slate-200 p-8">
      <div class="flex flex-col items-center text-center mb-8">
        <div class="w-12 h-12 rounded-2xl bg-rose-600 text-white flex items-center justify-center shadow-md mb-3">
          <Sparkles class="w-6 h-6" />
        </div>
        <h1 class="text-2xl font-bold text-slate-900">GlowStore</h1>
        <p class="text-sm text-slate-500 mt-1">Sistem E-Commerce & Manajemen Gudang Kosmetik</p>
      </div>

      <form @submit.prevent="submit" class="space-y-4">
        <div>
          <label class="block text-sm font-medium text-slate-700 mb-1.5">Username</label>
          <div class="relative">
            <User class="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
            <input
              v-model="form.username"
              type="text"
              placeholder="admin_glow"
              class="w-full pl-10 pr-4 py-2.5 rounded-xl border border-slate-300 text-sm focus:outline-none focus:ring-2 focus:ring-rose-500 focus:border-rose-500"
            />
          </div>
          <p v-if="form.errors.username" class="text-xs text-rose-600 mt-1">{{ form.errors.username }}</p>
        </div>

        <div>
          <label class="block text-sm font-medium text-slate-700 mb-1.5">Password</label>
          <div class="relative">
            <Lock class="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
            <input
              v-model="form.password"
              type="password"
              placeholder="••••••••"
              class="w-full pl-10 pr-4 py-2.5 rounded-xl border border-slate-300 text-sm focus:outline-none focus:ring-2 focus:ring-rose-500 focus:border-rose-500"
            />
          </div>
          <p v-if="form.errors.password" class="text-xs text-rose-600 mt-1">{{ form.errors.password }}</p>
        </div>

        <button
          type="submit"
          :disabled="form.processing"
          class="w-full py-2.5 rounded-xl bg-rose-600 hover:bg-rose-700 text-white font-semibold text-sm transition shadow-sm disabled:opacity-60 cursor-pointer"
        >
          {{ form.processing ? 'Memproses...' : 'Masuk ke Sistem' }}
        </button>
      </form>

      <div class="mt-6 pt-5 border-t border-slate-100 text-xs text-slate-500 text-center space-y-1">
        <p>Akun Demo: <span class="font-semibold text-slate-700">admin_glow</span> / <span class="font-semibold text-slate-700">password</span></p>
        <p>Staff Gudang: <span class="font-semibold text-slate-700">staff_medan</span> / <span class="font-semibold text-slate-700">password</span></p>
      </div>
    </div>
  </div>
</template>