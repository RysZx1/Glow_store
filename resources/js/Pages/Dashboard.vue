<script setup>
import { Head, Link } from '@inertiajs/vue3';
import AppLayout from '../Layouts/AppLayout.vue';
import {
    Package,
    Users,
    ShoppingBag,
    Wallet,
    AlertTriangle,
    CalendarX2,
    ArrowRight,
} from 'lucide-vue-next';

const props = defineProps({
    stats: {
        type: Object,
        default: () => ({}),
    },
    perluRestock: {
        type: Array,
        default: () => [],
    },
    kedaluwarsa: {
        type: Array,
        default: () => [],
    },
    pesananTerbaru: {
        type: Array,
        default: () => [],
    },
});

const formatRupiah = (value) => {
    const num = Number(value || 0);
    return new Intl.NumberFormat('id-ID', {
        style: 'currency',
        currency: 'IDR',
        maximumFractionDigits: 0,
    }).format(num);
};

const formatTanggal = (value) => {
    if (!value) return '-';
    return new Date(value).toLocaleDateString('id-ID', {
        day: '2-digit',
        month: 'short',
        year: 'numeric',
    });
};

const badgeStatus = (status) => {
    const s = String(status || '').toLowerCase();
    if (s === 'selesai' || s === 'lunas') return 'bg-emerald-100 text-emerald-700';
    if (s === 'dikirim' || s === 'diproses') return 'bg-sky-100 text-sky-700';
    if (s === 'dibatalkan' || s === 'retur' || s === 'gagal') return 'bg-rose-100 text-rose-700';
    return 'bg-amber-100 text-amber-700';
};
</script>

<template>
    <Head title="Dashboard — GlowStore" />

    <AppLayout title="Dashboard">
        <div class="space-y-6">
            <!-- Header -->
            <div>
                <h1 class="text-2xl font-bold text-slate-900">Dashboard</h1>
                <p class="text-sm text-slate-500 mt-1">
                    Ringkasan operasional, stok gudang, dan pesanan terbaru GlowStore.
                </p>
            </div>

            <!-- Kartu Statistik -->
            <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
                <div class="bg-white rounded-2xl border border-slate-200 p-5 flex items-center gap-4 shadow-sm">
                    <div class="w-12 h-12 rounded-xl bg-rose-50 text-rose-600 flex items-center justify-center shrink-0">
                        <Package class="w-6 h-6" />
                    </div>
                    <div>
                        <p class="text-xs font-medium text-slate-500 uppercase tracking-wide">Total Produk</p>
                        <p class="text-2xl font-bold text-slate-900">{{ stats.total_produk ?? 0 }}</p>
                    </div>
                </div>

                <div class="bg-white rounded-2xl border border-slate-200 p-5 flex items-center gap-4 shadow-sm">
                    <div class="w-12 h-12 rounded-xl bg-sky-50 text-sky-600 flex items-center justify-center shrink-0">
                        <Users class="w-6 h-6" />
                    </div>
                    <div>
                        <p class="text-xs font-medium text-slate-500 uppercase tracking-wide">Total Pelanggan</p>
                        <p class="text-2xl font-bold text-slate-900">{{ stats.total_pelanggan ?? 0 }}</p>
                    </div>
                </div>

                <div class="bg-white rounded-2xl border border-slate-200 p-5 flex items-center gap-4 shadow-sm">
                    <div class="w-12 h-12 rounded-xl bg-violet-50 text-violet-600 flex items-center justify-center shrink-0">
                        <ShoppingBag class="w-6 h-6" />
                    </div>
                    <div>
                        <p class="text-xs font-medium text-slate-500 uppercase tracking-wide">Total Pesanan</p>
                        <p class="text-2xl font-bold text-slate-900">{{ stats.total_pesanan ?? 0 }}</p>
                    </div>
                </div>

                <div class="bg-white rounded-2xl border border-slate-200 p-5 flex items-center gap-4 shadow-sm">
                    <div class="w-12 h-12 rounded-xl bg-emerald-50 text-emerald-600 flex items-center justify-center shrink-0">
                        <Wallet class="w-6 h-6" />
                    </div>
                    <div>
                        <p class="text-xs font-medium text-slate-500 uppercase tracking-wide">Total Omzet</p>
                        <p class="text-xl font-bold text-slate-900">{{ formatRupiah(stats.total_omzet) }}</p>
                    </div>
                </div>

                <div class="bg-white rounded-2xl border border-slate-200 p-5 flex items-center gap-4 shadow-sm">
                    <div class="w-12 h-12 rounded-xl bg-amber-50 text-amber-600 flex items-center justify-center shrink-0">
                        <AlertTriangle class="w-6 h-6" />
                    </div>
                    <div>
                        <p class="text-xs font-medium text-slate-500 uppercase tracking-wide">Perlu Restock</p>
                        <p class="text-2xl font-bold text-amber-600">{{ stats.jumlah_restock ?? 0 }}</p>
                    </div>
                </div>

                <div class="bg-white rounded-2xl border border-slate-200 p-5 flex items-center gap-4 shadow-sm">
                    <div class="w-12 h-12 rounded-xl bg-red-50 text-red-600 flex items-center justify-center shrink-0">
                        <CalendarX2 class="w-6 h-6" />
                    </div>
                    <div>
                        <p class="text-xs font-medium text-slate-500 uppercase tracking-wide">Produk Kedaluwarsa</p>
                        <p class="text-2xl font-bold text-red-600">{{ stats.jumlah_kedaluwarsa ?? 0 }}</p>
                    </div>
                </div>
            </div>

            <!-- Grid Peringatan Stok -->
            <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
                <!-- Perlu Restock -->
                <div class="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">
                    <div class="px-5 py-4 border-b border-slate-100 flex items-center justify-between">
                        <div class="flex items-center gap-2">
                            <AlertTriangle class="w-4 h-4 text-amber-500" />
                            <h2 class="font-semibold text-slate-900">Stok Perlu Restock</h2>
                        </div>
                        <Link
                            href="/stok"
                            class="text-xs font-medium text-rose-600 hover:text-rose-700 inline-flex items-center gap-1"
                        >
                            Kelola Stok <ArrowRight class="w-3.5 h-3.5" />
                        </Link>
                    </div>
                    <div class="overflow-x-auto">
                        <table class="w-full text-sm">
                            <thead class="bg-slate-50 text-slate-500 text-xs uppercase">
                                <tr>
                                    <th class="px-5 py-3 text-left font-medium">Produk</th>
                                    <th class="px-5 py-3 text-left font-medium">Gudang</th>
                                    <th class="px-5 py-3 text-right font-medium">Stok / Min</th>
                                </tr>
                            </thead>
                            <tbody class="divide-y divide-slate-100">
                                <tr v-if="!perluRestock.length">
                                    <td colspan="3" class="px-5 py-6 text-center text-slate-400">
                                        Semua stok aman.
                                    </td>
                                </tr>
                                <tr v-for="(item, idx) in perluRestock" :key="idx" class="hover:bg-slate-50">
                                    <td class="px-5 py-3">
                                        <p class="font-medium text-slate-800">{{ item.nama_produk }}</p>
                                        <p class="text-xs text-slate-400">{{ item.kode_sku }}</p>
                                    </td>
                                    <td class="px-5 py-3 text-slate-600">{{ item.nama_gudang }}</td>
                                    <td class="px-5 py-3 text-right">
                                        <span class="font-semibold text-amber-600">{{ item.jumlah_stok }}</span>
                                        <span class="text-slate-400"> / {{ item.stok_minimum }}</span>
                                    </td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                </div>

                <!-- Produk Kedaluwarsa -->
                <div class="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">
                    <div class="px-5 py-4 border-b border-slate-100 flex items-center justify-between">
                        <div class="flex items-center gap-2">
                            <CalendarX2 class="w-4 h-4 text-red-500" />
                            <h2 class="font-semibold text-slate-900">Produk Kedaluwarsa</h2>
                        </div>
                        <Link
                            href="/produk"
                            class="text-xs font-medium text-rose-600 hover:text-rose-700 inline-flex items-center gap-1"
                        >
                            Lihat Produk <ArrowRight class="w-3.5 h-3.5" />
                        </Link>
                    </div>
                    <div class="overflow-x-auto">
                        <table class="w-full text-sm">
                            <thead class="bg-slate-50 text-slate-500 text-xs uppercase">
                                <tr>
                                    <th class="px-5 py-3 text-left font-medium">Produk</th>
                                    <th class="px-5 py-3 text-left font-medium">Gudang</th>
                                    <th class="px-5 py-3 text-right font-medium">Kedaluwarsa</th>
                                </tr>
                            </thead>
                            <tbody class="divide-y divide-slate-100">
                                <tr v-if="!kedaluwarsa.length">
                                    <td colspan="3" class="px-5 py-6 text-center text-slate-400">
                                        Tidak ada produk kedaluwarsa.
                                    </td>
                                </tr>
                                <tr v-for="(item, idx) in kedaluwarsa" :key="idx" class="hover:bg-slate-50">
                                    <td class="px-5 py-3">
                                        <p class="font-medium text-slate-800">{{ item.nama_produk }}</p>
                                        <p class="text-xs text-slate-400">{{ item.kode_sku }}</p>
                                    </td>
                                    <td class="px-5 py-3 text-slate-600">{{ item.nama_gudang }}</td>
                                    <td class="px-5 py-3 text-right font-medium text-red-600">
                                        {{ formatTanggal(item.tanggal_kedaluwarsa) }}
                                    </td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <!-- Pesanan Terbaru -->
            <div class="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">
                <div class="px-5 py-4 border-b border-slate-100 flex items-center justify-between">
                    <h2 class="font-semibold text-slate-900">Pesanan Terbaru</h2>
                    <Link
                        href="/pesanan"
                        class="text-xs font-medium text-rose-600 hover:text-rose-700 inline-flex items-center gap-1"
                    >
                        Semua Pesanan <ArrowRight class="w-3.5 h-3.5" />
                    </Link>
                </div>
                <div class="overflow-x-auto">
                    <table class="w-full text-sm">
                        <thead class="bg-slate-50 text-slate-500 text-xs uppercase">
                            <tr>
                                <th class="px-5 py-3 text-left font-medium">Kode</th>
                                <th class="px-5 py-3 text-left font-medium">Pelanggan</th>
                                <th class="px-5 py-3 text-left font-medium">Gudang</th>
                                <th class="px-5 py-3 text-left font-medium">Tanggal</th>
                                <th class="px-5 py-3 text-right font-medium">Total</th>
                                <th class="px-5 py-3 text-center font-medium">Status</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-slate-100">
                            <tr v-if="!pesananTerbaru.length">
                                <td colspan="6" class="px-5 py-6 text-center text-slate-400">
                                    Belum ada pesanan.
                                </td>
                            </tr>
                            <tr
                                v-for="(row, idx) in pesananTerbaru"
                                :key="row.id_pesanan ?? idx"
                                class="hover:bg-slate-50"
                            >
                                <td class="px-5 py-3 font-medium text-rose-600">
                                    <Link
                                        v-if="row.id_pesanan"
                                        :href="`/pesanan/${row.id_pesanan}`"
                                        class="hover:underline"
                                    >
                                        {{ row.kode_pesanan }}
                                    </Link>
                                    <span v-else>{{ row.kode_pesanan }}</span>
                                </td>
                                <td class="px-5 py-3 text-slate-700">
                                    {{ row.nama_pelanggan || row.pelanggan || '-' }}
                                </td>
                                <td class="px-5 py-3 text-slate-600">
                                    {{ row.nama_gudang || row.gudang || '-' }}
                                </td>
                                <td class="px-5 py-3 text-slate-500">
                                    {{ formatTanggal(row.tanggal_pesan) }}
                                </td>
                                <td class="px-5 py-3 text-right font-semibold text-slate-900">
                                    {{ formatRupiah(row.total_harga) }}
                                </td>
                                <td class="px-5 py-3 text-center">
                                    <span
                                        class="inline-flex px-2.5 py-1 rounded-full text-xs font-medium capitalize"
                                        :class="badgeStatus(row.status_pesanan)"
                                    >
                                        {{ row.status_pesanan || '-' }}
                                    </span>
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </AppLayout>
</template>