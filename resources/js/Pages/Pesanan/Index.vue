<script setup>
import { ref, computed } from 'vue';
import { Head, Link, router, useForm } from '@inertiajs/vue3';
import AppLayout from '../../Layouts/AppLayout.vue';
import { Search, Plus, Eye, Trash2, X } from 'lucide-vue-next';

const props = defineProps({
    pesanan: { type: [Array, Object], default: () => [] },
    pelanggan: { type: Array, default: () => [] },
    gudang: { type: Array, default: () => [] },
    produk: { type: Array, default: () => [] },
    filters: { type: Object, default: () => ({}) },
});

const pesananRows = computed(() => (Array.isArray(props.pesanan) ? props.pesanan : props.pesanan?.data || []));

const search = ref(props.filters.search || '');
const status = ref(props.filters.status || '');
const showCheckoutModal = ref(false);

const form = useForm({
    kode_pesanan: '',
    id_pelanggan: '',
    id_gudang: '',
    kurir: 'JNE Reguler',
    items: [{ id_produk: '', qty: 1 }],
});

const applyFilter = () => {
    router.get(
        '/pesanan',
        {
            search: search.value || undefined,
            status: status.value || undefined,
        },
        { preserveState: true, replace: true }
    );
};

const openCheckout = () => {
    form.clearErrors();
    form.kode_pesanan = '';
    form.id_pelanggan = props.pelanggan[0]?.id_pelanggan || '';
    form.id_gudang = props.gudang[0]?.id_gudang || '';
    form.kurir = 'JNE Reguler';
    form.items = [{ id_produk: props.produk[0]?.id_produk || '', qty: 1 }];
    showCheckoutModal.value = true;
};

const addItem = () => {
    form.items.push({ id_produk: props.produk[0]?.id_produk || '', qty: 1 });
};

const removeItem = (idx) => {
    if (form.items.length > 1) form.items.splice(idx, 1);
};

const estimasiTotal = computed(() => {
    return form.items.reduce((sum, item) => {
        const prod = props.produk.find((p) => Number(p.id_produk) === Number(item.id_produk));
        return sum + Number(prod?.harga || 0) * Number(item.qty || 0);
    }, 0);
});

const submitCheckout = () => {
    form.post('/pesanan', {
        preserveScroll: true,
        onSuccess: () => {
            showCheckoutModal.value = false;
            form.reset();
        },
    });
};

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

const badgeStatus = (s) => {
    const val = String(s || '').toLowerCase();
    if (val === 'selesai' || val === 'lunas') return 'bg-emerald-100 text-emerald-700';
    if (val === 'dikirim' || val === 'diproses') return 'bg-sky-100 text-sky-700';
    if (val === 'dibatalkan' || val === 'retur' || val === 'gagal') return 'bg-rose-100 text-rose-700';
    return 'bg-amber-100 text-amber-700';
};
</script>

<template>
    <Head title="Pesanan — GlowStore" />

    <AppLayout title="Pesanan">
        <div class="space-y-6">
            <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
                <div>
                    <h1 class="text-2xl font-bold text-slate-900">Daftar Pesanan</h1>
                    <p class="text-sm text-slate-500 mt-1">
                        Kelola transaksi checkout, pembayaran, pengiriman, dan pembatalan pesanan.
                    </p>
                </div>
                <button
                    @click="openCheckout"
                    class="inline-flex items-center justify-center gap-2 px-4 py-2.5 rounded-xl bg-rose-600 hover:bg-rose-700 text-white text-sm font-semibold cursor-pointer"
                >
                    <Plus class="w-4 h-4" />
                    Buat Pesanan Baru
                </button>
            </div>

            <!-- Filter -->
            <form
                @submit.prevent="applyFilter"
                class="bg-white p-4 rounded-2xl border border-slate-200 shadow-sm flex flex-col sm:flex-row gap-3"
            >
                <div class="relative flex-1">
                    <Search class="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
                    <input
                        v-model="search"
                        type="text"
                        placeholder="Cari kode pesanan atau nama pelanggan..."
                        class="w-full pl-10 pr-4 py-2 rounded-xl border border-slate-300 text-sm focus:outline-none focus:ring-2 focus:ring-rose-500"
                    />
                </div>
                <select
                    v-model="status"
                    class="px-3.5 py-2 rounded-xl border border-slate-300 text-sm focus:outline-none focus:ring-2 focus:ring-rose-500"
                >
                    <option value="">Semua Status</option>
                    <option value="menunggu">Menunggu</option>
                    <option value="diproses">Diproses</option>
                    <option value="dikirim">Dikirim</option>
                    <option value="selesai">Selesai</option>
                    <option value="dibatalkan">Dibatalkan</option>
                    <option value="retur">Retur</option>
                </select>
                <button
                    type="submit"
                    class="px-5 py-2 rounded-xl bg-slate-900 hover:bg-slate-800 text-white text-sm font-semibold cursor-pointer"
                >
                    Cari
                </button>
            </form>

            <!-- Tabel Pesanan -->
            <div class="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">
                <div class="overflow-x-auto">
                    <table class="w-full text-sm">
                        <thead class="bg-slate-50 text-slate-500 text-xs uppercase">
                            <tr>
                                <th class="px-5 py-3 text-left font-medium">Kode</th>
                                <th class="px-5 py-3 text-left font-medium">Pelanggan</th>
                                <th class="px-5 py-3 text-left font-medium">Gudang Asal</th>
                                <th class="px-5 py-3 text-left font-medium">Tanggal</th>
                                <th class="px-5 py-3 text-right font-medium">Total</th>
                                <th class="px-5 py-3 text-center font-medium">Status</th>
                                <th class="px-5 py-3 text-right font-medium">Aksi</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-slate-100">
                            <tr v-if="!pesananRows.length">
                                <td colspan="7" class="px-5 py-8 text-center text-slate-400">
                                    Pesanan tidak ditemukan.
                                </td>
                            </tr>
                            <tr
                                v-for="(row, idx) in pesananRows"
                                :key="row.id_pesanan ?? idx"
                                class="hover:bg-slate-50"
                            >
                                <td class="px-5 py-3 font-semibold text-rose-600">{{ row.kode_pesanan }}</td>
                                <td class="px-5 py-3 text-slate-800">
                                    {{ row.nama_pelanggan || row.pelanggan || '-' }}
                                </td>
                                <td class="px-5 py-3 text-slate-600">
                                    {{ row.nama_gudang || row.gudang || '-' }}
                                </td>
                                <td class="px-5 py-3 text-slate-500">{{ formatTanggal(row.tanggal_pesan) }}</td>
                                <td class="px-5 py-3 text-right font-semibold text-slate-900">
                                    {{ formatRupiah(row.total_harga) }}
                                </td>
                                <td class="px-5 py-3 text-center">
                                    <span
                                        class="inline-flex px-2.5 py-1 rounded-full text-xs font-medium capitalize"
                                        :class="badgeStatus(row.status_pesanan)"
                                    >
                                        {{ row.status_pesanan }}
                                    </span>
                                </td>
                                <td class="px-5 py-3 text-right">
                                    <Link
                                        :href="`/pesanan/${row.id_pesanan}`"
                                        class="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg bg-slate-100 hover:bg-slate-200 text-slate-700 text-xs font-semibold"
                                    >
                                        <Eye class="w-3.5 h-3.5" />
                                        Detail
                                    </Link>
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Modal Checkout -->
        <div
            v-if="showCheckoutModal"
            class="fixed inset-0 z-50 bg-slate-900/50 flex items-center justify-center p-4"
        >
            <div class="bg-white rounded-2xl w-full max-w-2xl shadow-xl overflow-hidden max-h-[90vh] flex flex-col">
                <div class="px-6 py-4 border-b border-slate-100 flex items-center justify-between">
                    <h2 class="text-lg font-bold text-slate-900">Checkout Pesanan Baru</h2>
                    <button
                        @click="showCheckoutModal = false"
                        class="text-slate-400 hover:text-slate-600 cursor-pointer"
                    >
                        <X class="w-5 h-5" />
                    </button>
                </div>
                <form @submit.prevent="submitCheckout" class="p-6 space-y-4 overflow-y-auto">
                    <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                        <div>
                            <label class="block text-sm font-medium text-slate-700 mb-1">Pelanggan</label>
                            <select
                                v-model="form.id_pelanggan"
                                required
                                class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm focus:outline-none focus:ring-2 focus:ring-rose-500"
                            >
                                <option value="" disabled>Pilih pelanggan</option>
                                <option v-for="pl in pelanggan" :key="pl.id_pelanggan" :value="pl.id_pelanggan">
                                    {{ pl.nama }}
                                </option>
                            </select>
                        </div>

                        <div>
                            <label class="block text-sm font-medium text-slate-700 mb-1">Gudang Asal</label>
                            <select
                                v-model="form.id_gudang"
                                required
                                class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm focus:outline-none focus:ring-2 focus:ring-rose-500"
                            >
                                <option value="" disabled>Pilih gudang</option>
                                <option v-for="g in gudang" :key="g.id_gudang" :value="g.id_gudang">
                                    {{ g.nama_gudang }}
                                </option>
                            </select>
                        </div>

                        <div>
                            <label class="block text-sm font-medium text-slate-700 mb-1">
                                Kode Pesanan (opsional)
                            </label>
                            <input
                                v-model="form.kode_pesanan"
                                type="text"
                                placeholder="Otomatis jika dikosongkan"
                                class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm focus:outline-none focus:ring-2 focus:ring-rose-500"
                            />
                        </div>

                        <div>
                            <label class="block text-sm font-medium text-slate-700 mb-1">Kurir</label>
                            <select
                                v-model="form.kurir"
                                class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm focus:outline-none focus:ring-2 focus:ring-rose-500"
                            >
                                <option value="JNE Reguler">JNE Reguler</option>
                                <option value="J&T Express">J&T Express</option>
                                <option value="SiCepat">SiCepat</option>
                                <option value="Pos Indonesia">Pos Indonesia</option>
                            </select>
                        </div>
                    </div>

                    <div class="space-y-2 pt-2">
                        <div class="flex items-center justify-between">
                            <label class="text-sm font-semibold text-slate-800">Daftar Produk</label>
                            <button
                                type="button"
                                @click="addItem"
                                class="text-xs font-semibold text-rose-600 hover:text-rose-700 cursor-pointer"
                            >
                                + Tambah Baris
                            </button>
                        </div>
                        <div v-for="(item, idx) in form.items" :key="idx" class="flex items-center gap-2">
                            <select
                                v-model="item.id_produk"
                                required
                                class="flex-1 px-3 py-2 rounded-xl border border-slate-300 text-sm focus:outline-none focus:ring-2 focus:ring-rose-500"
                            >
                                <option value="" disabled>Pilih produk</option>
                                <option v-for="p in produk" :key="p.id_produk" :value="p.id_produk">
                                    {{ p.kode_sku }} — {{ p.nama_produk }} ({{ formatRupiah(p.harga) }})
                                </option>
                            </select>
                            <input
                                v-model.number="item.qty"
                                type="number"
                                min="1"
                                required
                                class="w-24 px-3 py-2 rounded-xl border border-slate-300 text-sm focus:outline-none focus:ring-2 focus:ring-rose-500"
                            />
                            <button
                                type="button"
                                @click="removeItem(idx)"
                                :disabled="form.items.length === 1"
                                class="p-2 rounded-lg text-rose-500 hover:bg-rose-50 disabled:opacity-30 cursor-pointer"
                            >
                                <Trash2 class="w-4 h-4" />
                            </button>
                        </div>
                    </div>

                    <div class="bg-slate-50 rounded-xl p-4 flex items-center justify-between border border-slate-200">
                        <span class="text-sm font-medium text-slate-600">Estimasi Total</span>
                        <span class="text-lg font-bold text-slate-900">{{ formatRupiah(estimasiTotal) }}</span>
                    </div>

                    <div class="flex justify-end gap-2 pt-2">
                        <button
                            type="button"
                            @click="showCheckoutModal = false"
                            class="px-4 py-2 rounded-xl border border-slate-300 text-sm cursor-pointer"
                        >
                            Batal
                        </button>
                        <button
                            type="submit"
                            :disabled="form.processing"
                            class="px-5 py-2 rounded-xl bg-rose-600 hover:bg-rose-700 text-white text-sm font-semibold disabled:opacity-60 cursor-pointer"
                        >
                            {{ form.processing ? 'Memproses...' : 'Buat Pesanan' }}
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </AppLayout>
</template>