<script setup>
import { computed } from 'vue';
import { Link, usePage, router } from '@inertiajs/vue3';
import {
  LayoutDashboard,
  Sparkles,
  Warehouse,
  ShoppingBag,
  FileBarChart2,
  Tags,
  Truck,
  Building2,
  Users,
  LogOut,
  CheckCircle2,
  AlertCircle,
} from 'lucide-vue-next';

const page = usePage();
const user = computed(() => page.props.auth?.user);
const flash = computed(() => page.props.flash || {});
const isAdmin = computed(() => user.value?.role === 'admin');

const navItems = computed(() => {
  const base = [
    { label: 'Dashboard', href: '/dashboard', icon: LayoutDashboard },
    { label: 'Produk', href: '/produk', icon: Sparkles },
    { label: 'Stok & Log', href: '/stok', icon: Warehouse },
    { label: 'Pesanan', href: '/pesanan', icon: ShoppingBag },
    { label: 'Laporan', href: '/laporan', icon: FileBarChart2 },
  ];
  if (isAdmin.value) {
    base.push(
      { label: 'Kategori', href: '/kategori', icon: Tags },
      { label: 'Pemasok', href: '/pemasok', icon: Truck },
      { label: 'Gudang', href: '/gudang', icon: Building2 },
      { label: 'Pelanggan', href: '/pelanggan', icon: Users },
    );
  }
  return base;
});

const isActive = (href) => page.url === href || page.url.startsWith(`${href}/`);
const logout = () => router.post('/logout');
</script>

<template>
  <div class="min-h-screen flex bg-slate-50 text-slate-900">
    <!-- Sidebar -->
    <aside class="w-64 shrink-0 bg-white border-r border-slate-200 flex flex-col">
      <div class="px-6 py-5 border-b border-slate-100">
        <div class="flex items-center gap-2.5">
          <div class="w-9 h-9 rounded-xl bg-rose-600 text-white flex items-center justify-center shadow-sm">
            <Sparkles class="w-5 h-5" />
          </div>
          <div>
            <p class="font-bold text-slate-900 leading-tight">GlowStore</p>
            <p class="text-[11px] text-slate-500">Kosmetik & Gudang</p>
          </div>
        </div>
      </div>

      <nav class="flex-1 px-3 py-4 space-y-1 overflow-y-auto">
        <Link
          v-for="item in navItems"
          :key="item.href"
          :href="item.href"
          class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium transition"
          :class="isActive(item.href)
            ? 'bg-rose-50 text-rose-700'
            : 'text-slate-600 hover:bg-slate-100 hover:text-slate-900'"
        >
          <component :is="item.icon" class="w-4 h-4 shrink-0" />
          <span>{{ item.label }}</span>
        </Link>
      </nav>

      <div class="p-4 border-t border-slate-100">
        <div class="mb-3 px-2">
          <p class="text-sm font-semibold text-slate-800 truncate">{{ user?.nama }}</p>
          <p class="text-xs text-slate-500 uppercase tracking-wide">{{ user?.role }}</p>
        </div>
        <button
          @click="logout"
          class="w-full flex items-center justify-center gap-2 px-3 py-2 rounded-xl text-sm font-medium text-rose-600 hover:bg-rose-50 border border-rose-200 transition cursor-pointer"
        >
          <LogOut class="w-4 h-4" />
          <span>Logout</span>
        </button>
      </div>
    </aside>

    <!-- Main Content -->
    <main class="flex-1 min-w-0">
      <div class="max-w-7xl mx-auto p-6 space-y-5">
        <div
          v-if="flash.success"
          class="flex items-center gap-2.5 px-4 py-3 rounded-xl bg-emerald-50 border border-emerald-200 text-emerald-800 text-sm"
        >
          <CheckCircle2 class="w-4 h-4 shrink-0" />
          <span>{{ flash.success }}</span>
        </div>

        <div
          v-if="flash.error"
          class="flex items-center gap-2.5 px-4 py-3 rounded-xl bg-rose-50 border border-rose-200 text-rose-800 text-sm"
        >
          <AlertCircle class="w-4 h-4 shrink-0" />
          <span>{{ flash.error }}</span>
        </div>

        <slot />
      </div>
    </main>
  </div>
</template>