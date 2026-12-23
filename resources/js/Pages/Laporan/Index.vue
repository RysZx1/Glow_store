<script setup>
import { ref, computed } from 'vue';
import { Head } from '@inertiajs/vue3';
import AppLayout from '../../Layouts/AppLayout.vue';
import { FileBarChart2, Package, CreditCard, Printer } from 'lucide-vue-next';

const props = defineProps({
    penjualan: { type: [Array, Object], default: () => [] },
    ringkasanOmzet: { type: Object, default: () => ({}) },
    stok: { type: [Array, Object], default: () => [] },
    pembayaranPengiriman: { type: [Array, Object], default: () => [] },
});

const activeTab = ref('penjualan');

const stokRows = computed(() => (Array.isArray(props.stok) ? props.stok : props.stok?.data || []));
const bayarKirimRows = computed(() =>
    Array.isArray(props.pembayaranPengiriman)
        ? props.pembayaranPengiriman
        : props.pembayaranPengiriman?.data || []
);

const rataRataOmzet = computed(() => {
    const jumlah = Number(props.ringkasanOmzet.jumlah_pesanan || 0);
    const total = Number(props.ringkasanOmzet.total_omzet || 0);
    return jumlah > 0 ? total / jumlah : 0;
});

const formatRupiah = (val) =>
    new Intl.NumberFormat('id-ID', {
        style: 'currency',
        currency: 'IDR',
        maximumFractionDigits: 0,
    }).format(Number(val || 0));

const formatTanggal = (val) => {
    if (!val) return '-';
    return new Date(val).toLocaleDateString('id-ID', {
        day: '2-digit',
        month: 'short',
        year: 'numeric',
    });
};

const printReport = () => window.print();
</script>

<template>
    <Head title="Laporan — GlowStore" />

    <AppLayout title="Laporan">
        <div class="space-y-6">
            <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4 print:hidden">
                <div>
                    <h1 class="text-2xl font-bold text-slate-900">Laporan Operasional</h1>
                    <p class="text-sm text-slate-500 mt-1">
                        Rekap penjualan, stok inventori, serta status pembayaran dan pengiriman.
                    </p>
                </div>
                <button
                    @click="printReport"
                    class="inline-flex items-center justify-center gap-2 px-4 py-2.5 rounded-xl bg-slate-900 hover:bg-slate-800 text-white text-sm font-semibold cursor-pointer"
                >
                    <Printer class="w-4 h-4" />
                    Cetak / Simpan PDF
                </button>
            </div>

            <!-- Tabs -->
            <div class="flex flex-wrap gap-2 border-b border-slate-200 print:hidden">
                <button
                    @click="activeTab = 'penjualan'"
                    class="px-4 py-2.5 text-sm font-semibold border-b-2 transition cursor-pointer inline-flex items-center gap-2"
                    :class="
                        activeTab === 'penjualan'
                            ? 'border-rose-600 text-rose-600'
                            : 'border-transparent text-slate-500 hover:text-slate-800'
                    "
                >
                    <FileBarChart2 class="w-4 h-4" />
                    Penjualan & Omzet
                </button>
                <button
                    @click="activeTab = 'stok'"
                    class="px-4 py-2.5 text-sm font-semibold border-b-2 transition cursor-pointer inline-flex items-center gap-2"
                    :class="
                        activeTab === 'stok'
                            ? 'border-rose-600 text-rose-600'
                            : 'border-transparent text-slate-500 hover:text-slate-800'
                    "
                >
                    <Package class="w-4 h-4" />
                    Stok Gudang
                </button>
                <button
                    @click="activeTab = 'pengiriman'"
                    class="px-4 py-2.5 text-sm font-semibold border-b-2 transition cursor-pointer inline-flex items-center gap-2"
                    :class="
                        activeTab === 'pengiriman'
                            ? 'border-rose-600 text-rose-600'
                            : 'border-transparent text-slate-500 hover:text-slate-800'
                    "
                >
                    <CreditCard class="w-4 h-4" />
                    Pembayaran & Pengiriman
                </button>
            </div>

            <!-- Tab 1: Penjualan & Omzet -->
            <div v-if="activeTab === 'penjualan'" class="space-y-4">
                <div class="grid grid-cols-1 sm:grid-cols-3 gap-4">
                    <div class="bg-white rounded-2xl border border-slate-200 p-5 shadow-sm">
                        <p class="text-xs font-medium text-slate-500 uppercase">Total Omzet</p>
                        <p class="text-xl font-bold text-emerald-600 mt-1">
                            {{ formatRupiah(ringkasanOmzet.total_omzet ?? 0) }}
                        </p>
                    </div>
                    <div class="bg-white rounded-2xl border border-slate-200 p-5 shadow-sm">
                        <p class="text-xs font-medium text-slate-500 uppercase">Jumlah Transaksi</p>
                        <p class="text-xl font-bold text-slate-900 mt-1">
                            {{ ringkasanOmzet.jumlah_pesanan ?? bayarKirimRows.length }}
                        </p>
                    </div>
                    <div class="bg-white rounded-2xl border border-slate-200 p-5 shadow-sm">
                        <p class="text-xs font-medium text-slate-500 uppercase">Rata-rata Pesanan</p>
                        <p class="text-xl font-bold text-slate-900 mt-1">
                            {{ formatRupiah(rataRataOmzet) }}
                        </p>
                    </div>
                </div>

                <div class="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">
                    <div class="overflow-x-auto">
                        <table class="w-full text-sm">
                            <thead class="bg-slate-50 text-slate-500 text-xs uppercase">
                                <tr>
                                    <th class="px-5 py-3 text-left font-medium">Kode</th>
                                    <th class="px-5 py-3 text-left font-medium">Pelanggan</th>
                                    <th class="px-5 py-3 text-left font-medium">Gudang</th>
                                    <th class="px-5 py-3 text-left font-medium">Tanggal</th>
                                    <th class="px-5 py-3 text-center font-medium">Status</th>
                                    <th class="px-5 py-3 text-right font-medium">Total</th>
                                </tr>
                            </thead>
                            <tbody class="divide-y divide-slate-100">
                                <tr v-if="!bayarKirimRows.length">
                                    <td colspan="6" class="px-5 py-8 text-center text-slate-400">
                                        Belum ada data penjualan.
                                    </td>
                                </tr>
                                <tr v-for="(row, idx) in bayarKirimRows" :key="idx" class="hover:bg-slate-50">
                                    <td class="px-5 py-3 font-semibold text-rose-600">{{ row.kode_pesanan }}</td>
                                    <td class="px-5 py-3 text-slate-800">{{ row.nama_pelanggan || row.pelanggan || '-' }}</td>
                                    <td class="px-5 py-3 text-slate-600">{{ row.nama_gudang || row.gudang || '-' }}</td>
                                    <td class="px-5 py-3 text-slate-500">{{ formatTanggal(row.tanggal_pesan) }}</td>
                                    <td class="px-5 py-3 text-center capitalize">{{ row.status_pesanan || '-' }}</td>
                                    <td class="px-5 py-3 text-right font-semibold text-slate-900">
                                        {{ formatRupiah(row.total_harga) }}
                                    </td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <!-- Tab 2: Stok Gudang -->
            <div v-else-if="activeTab === 'stok'" class="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">
                <div class="overflow-x-auto">
                    <table class="w-full text-sm">
                        <thead class="bg-slate-50 text-slate-500 text-xs uppercase">
                            <tr>
                                <th class="px-5 py-3 text-left font-medium">SKU</th>
                                <th class="px-5 py-3 text-left font-medium">Produk</th>
                                <th class="px-5 py-3 text-left font-medium">Gudang</th>
                                <th class="px-5 py-3 text-center font-medium">Stok / Min</th>
                                <th class="px-5 py-3 text-left font-medium">Kedaluwarsa</th>
                                <th class="px-5 py-3 text-center font-medium">Status</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-slate-100">
                            <tr v-if="!stokRows.length">
                                <td colspan="6" class="px-5 py-8 text-center text-slate-400">
                                    Belum ada data stok.
                                </td>
                            </tr>
                            <tr v-for="(row, idx) in stokRows" :key="idx" class="hover:bg-slate-50">
                                <td class="px-5 py-3 font-mono text-xs text-slate-600">{{ row.kode_sku }}</td>
                                <td class="px-5 py-3 font-medium text-slate-900">{{ row.nama_produk }}</td>
                                <td class="px-5 py-3 text-slate-600">{{ row.nama_gudang }}</td>
                                <td class="px-5 py-3 text-center font-semibold">
                                    {{ row.jumlah_stok }} / {{ row.stok_minimum }}
                                </td>
                                <td class="px-5 py-3 text-slate-600">{{ formatTanggal(row.tanggal_kedaluwarsa) }}</td>
                                <td class="px-5 py-3 text-center">{{ row.status_stok || '-' }}</td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Tab 3: Pembayaran & Pengiriman -->
            <div v-else class="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">
                <div class="overflow-x-auto">
                    <table class="w-full text-sm">
                        <thead class="bg-slate-50 text-slate-500 text-xs uppercase">
                            <tr>
                                <th class="px-5 py-3 text-left font-medium">Kode Pesanan</th>
                                <th class="px-5 py-3 text-left font-medium">Pelanggan</th>
                                <th class="px-5 py-3 text-right font-medium">Total</th>
                                <th class="px-5 py-3 text-center font-medium">Status Bayar</th>
                                <th class="px-5 py-3 text-left font-medium">Kurir / Resi</th>
                                <th class="px-5 py-3 text-center font-medium">Status Kirim</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-slate-100">
                            <tr v-if="!bayarKirimRows.length">
                                <td colspan="6" class="px-5 py-8 text-center text-slate-400">
                                    Belum ada data pembayaran & pengiriman.
                                </td>
                            </tr>
                            <tr v-for="(row, idx) in bayarKirimRows" :key="idx" class="hover:bg-slate-50">
                                <td class="px-5 py-3 font-semibold text-rose-600">{{ row.kode_pesanan }}</td>
                                <td class="px-5 py-3 text-slate-800">{{ row.nama_pelanggan || row.pelanggan || '-' }}</td>
                                <td class="px-5 py-3 text-right font-semibold">
                                    {{ formatRupiah(row.total_harga ?? 0) }}
                                </td>
                                <td class="px-5 py-3 text-center capitalize">{{ row.status_bayar || '-' }}</td>
                                <td class="px-5 py-3 text-slate-600">
                                    {{ row.kurir || '-' }}
                                    <span v-if="row.no_resi" class="text-xs text-slate-400 block">{{ row.no_resi }}</span>
                                </td>
                                <td class="px-5 py-3 text-center capitalize">{{ row.status_kirim || '-' }}</td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </AppLayout>
</template>