<script setup>
import { ref, computed } from 'vue';
import { Head, router, useForm } from '@inertiajs/vue3';
import AppLayout from '../../Layouts/AppLayout.vue';
import { Search, Plus, PackagePlus, History, X } from 'lucide-vue-next';

const props = defineProps({
    stok: { type: [Array, Object], default: () => [] },
    logs: { type: [Array, Object], default: () => [] },
    produk: { type: Array, default: () => [] },
    gudang: { type: Array, default: () => [] },
    filters: { type: Object, default: () => ({}) },
});

const stokRows = computed(() => (Array.isArray(props.stok) ? props.stok : props.stok?.data || []));
const logRows = computed(() => (Array.isArray(props.logs) ? props.logs : props.logs?.data || []));

const search = ref(props.filters.search || props.filters.q || '');
const idGudang = ref(props.filters.id_gudang || '');
const status = ref(props.filters.status || '');
const activeTab = ref('stok');
const showRestockModal = ref(false);

const restockForm = useForm({
    id_produk: '',
    id_gudang: '',
    qty: 10,
    keterangan: '',
});

const applyFilter = () => {
    router.get(
        '/stok',
        {
            search: search.value || undefined,
            id_gudang: idGudang.value || undefined,
            status: status.value || undefined,
        },
        { preserveState: true, replace: true }
    );
};

const openRestock = (row = null) => {
    restockForm.clearErrors();
    restockForm.id_produk = row?.id_produk ?? (props.produk[0]?.id_produk || '');
    restockForm.id_gudang = row?.id_gudang ?? (props.gudang[0]?.id_gudang || '');
    restockForm.qty = 10;
    restockForm.keterangan = '';
    showRestockModal.value = true;
};

const submitRestock = () => {
    restockForm.post('/stok/restock', {
        preserveScroll: true,
        onSuccess: () => {
            showRestockModal.value = false;
            restockForm.reset();
        },
    });
};

const badgeStatusStok = (s) => {
    const val = String(s || '').toLowerCase();
    if (val.includes('kedaluwarsa')) return 'bg-red-100 text-red-700';
    if (val.includes('restock') || val.includes('menipis') || val.includes('habis')) {
        return 'bg-amber-100 text-amber-700';
    }
    return 'bg-emerald-100 text-emerald-700';
};

const badgeJenisLog = (j) => {
    const val = String(j || '').toLowerCase();
    if (val === 'masuk') return 'bg-emerald-100 text-emerald-700';
    if (val === 'keluar') return 'bg-rose-100 text-rose-700';
    if (val === 'batal' || val === 'retur') return 'bg-amber-100 text-amber-700';
    return 'bg-slate-100 text-slate-700';
};

const formatWaktu = (val) => {
    if (!val) return '-';
    return new Date(val).toLocaleString('id-ID', {
        day: '2-digit',
        month: 'short',
        year: 'numeric',
        hour: '2-digit',
        minute: '2-digit',
    });
};
</script>

<template>
    <Head title="Stok & Log — GlowStore" />

    <AppLayout title="Stok & Log">
        <div class="space-y-6">
            <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
                <div>
                    <h1 class="text-2xl font-bold text-slate-900">Stok Gudang & Riwayat Log</h1>
                    <p class="text-sm text-slate-500 mt-1">
                        Pantau stok per gudang dan lakukan restock via Stored Procedure.
                    </p>
                </div>
                <button
                    @click="openRestock()"
                    class="inline-flex items-center justify-center gap-2 px-4 py-2.5 rounded-xl bg-rose-600 hover:bg-rose-700 text-white text-sm font-semibold transition cursor-pointer"
                >
                    <Plus class="w-4 h-4" />
                    Restock Produk
                </button>
            </div>

            <!-- Tabs -->
            <div class="flex gap-2 border-b border-slate-200">
                <button
                    @click="activeTab = 'stok'"
                    class="px-4 py-2.5 text-sm font-semibold border-b-2 transition cursor-pointer inline-flex items-center gap-2"
                    :class="
                        activeTab === 'stok'
                            ? 'border-rose-600 text-rose-600'
                            : 'border-transparent text-slate-500 hover:text-slate-800'
                    "
                >
                    <PackagePlus class="w-4 h-4" />
                    Stok Per Gudang ({{ stokRows.length }})
                </button>
                <button
                    @click="activeTab = 'log'"
                    class="px-4 py-2.5 text-sm font-semibold border-b-2 transition cursor-pointer inline-flex items-center gap-2"
                    :class="
                        activeTab === 'log'
                            ? 'border-rose-600 text-rose-600'
                            : 'border-transparent text-slate-500 hover:text-slate-800'
                    "
                >
                    <History class="w-4 h-4" />
                    Riwayat Log ({{ logRows.length }})
                </button>
            </div>

            <!-- Tab Stok -->
            <div v-if="activeTab === 'stok'" class="space-y-4">
                <form
                    @submit.prevent="applyFilter"
                    class="bg-white p-4 rounded-2xl border border-slate-200 shadow-sm flex flex-col sm:flex-row gap-3"
                >
                    <div class="relative flex-1">
                        <Search class="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
                        <input
                            v-model="search"
                            type="text"
                            placeholder="Cari nama produk, SKU, atau merk..."
                            class="w-full pl-10 pr-4 py-2 rounded-xl border border-slate-300 text-sm focus:outline-none focus:ring-2 focus:ring-rose-500"
                        />
                    </div>
                    <select
                        v-model="idGudang"
                        class="px-3.5 py-2 rounded-xl border border-slate-300 text-sm focus:outline-none focus:ring-2 focus:ring-rose-500"
                    >
                        <option value="">Semua Gudang</option>
                        <option v-for="g in gudang" :key="g.id_gudang" :value="g.id_gudang">
                            {{ g.nama_gudang }}
                        </option>
                    </select>
                    <select
                        v-model="status"
                        class="px-3.5 py-2 rounded-xl border border-slate-300 text-sm focus:outline-none focus:ring-2 focus:ring-rose-500"
                    >
                        <option value="">Semua Status</option>
                        <option value="Aman">Aman</option>
                        <option value="Perlu Restock">Perlu Restock</option>
                        <option value="Kedaluwarsa">Kedaluwarsa</option>
                    </select>
                    <button
                        type="submit"
                        class="px-5 py-2 rounded-xl bg-slate-900 hover:bg-slate-800 text-white text-sm font-semibold cursor-pointer"
                    >
                        Filter
                    </button>
                </form>

                <div class="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">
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
                                    <th class="px-5 py-3 text-right font-medium">Aksi</th>
                                </tr>
                            </thead>
                            <tbody class="divide-y divide-slate-100">
                                <tr v-if="!stokRows.length">
                                    <td colspan="7" class="px-5 py-8 text-center text-slate-400">
                                        Data stok tidak ditemukan.
                                    </td>
                                </tr>
                                <tr v-for="(row, idx) in stokRows" :key="row.id_stok ?? idx" class="hover:bg-slate-50">
                                    <td class="px-5 py-3 font-mono text-xs text-slate-600">{{ row.kode_sku }}</td>
                                    <td class="px-5 py-3">
                                        <p class="font-medium text-slate-900">{{ row.nama_produk }}</p>
                                        <p class="text-xs text-slate-400">{{ row.merk || '' }}</p>
                                    </td>
                                    <td class="px-5 py-3 text-slate-600">{{ row.nama_gudang }}</td>
                                    <td class="px-5 py-3 text-center">
                                        <span
                                            class="font-bold"
                                            :class="
                                                Number(row.jumlah_stok) <= Number(row.stok_minimum)
                                                    ? 'text-amber-600'
                                                    : 'text-slate-900'
                                            "
                                        >
                                            {{ row.jumlah_stok }}
                                        </span>
                                        <span class="text-slate-400"> / {{ row.stok_minimum }}</span>
                                    </td>
                                    <td class="px-5 py-3 text-slate-600">{{ row.tanggal_kedaluwarsa || '-' }}</td>
                                    <td class="px-5 py-3 text-center">
                                        <span
                                            class="inline-flex px-2.5 py-1 rounded-full text-xs font-medium"
                                            :class="badgeStatusStok(row.status_stok)"
                                        >
                                            {{ row.status_stok || 'Aman' }}
                                        </span>
                                    </td>
                                    <td class="px-5 py-3 text-right">
                                        <button
                                            @click="openRestock(row)"
                                            class="px-3 py-1.5 rounded-lg bg-rose-50 hover:bg-rose-100 text-rose-600 text-xs font-semibold cursor-pointer"
                                        >
                                            + Restock
                                        </button>
                                    </td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <!-- Tab Log -->
            <div v-else class="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">
                <div class="overflow-x-auto">
                    <table class="w-full text-sm">
                        <thead class="bg-slate-50 text-slate-500 text-xs uppercase">
                            <tr>
                                <th class="px-5 py-3 text-left font-medium">Waktu</th>
                                <th class="px-5 py-3 text-left font-medium">Produk</th>
                                <th class="px-5 py-3 text-left font-medium">Gudang</th>
                                <th class="px-5 py-3 text-center font-medium">Jenis</th>
                                <th class="px-5 py-3 text-center font-medium">Qty</th>
                                <th class="px-5 py-3 text-left font-medium">User</th>
                                <th class="px-5 py-3 text-left font-medium">Keterangan</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-slate-100">
                            <tr v-if="!logRows.length">
                                <td colspan="7" class="px-5 py-8 text-center text-slate-400">
                                    Belum ada riwayat pergerakan stok.
                                </td>
                            </tr>
                            <tr v-for="(log, idx) in logRows" :key="log.id_log ?? idx" class="hover:bg-slate-50">
                                <td class="px-5 py-3 text-xs text-slate-500 whitespace-nowrap">
                                    {{ formatWaktu(log.waktu) }}
                                </td>
                                <td class="px-5 py-3 font-medium text-slate-900">
                                    {{ log.produk?.nama_produk || log.nama_produk || '-' }}
                                </td>
                                <td class="px-5 py-3 text-slate-600">
                                    {{ log.gudang?.nama_gudang || log.nama_gudang || '-' }}
                                </td>
                                <td class="px-5 py-3 text-center">
                                    <span
                                        class="inline-flex px-2.5 py-1 rounded-full text-xs font-medium capitalize"
                                        :class="badgeJenisLog(log.jenis)"
                                    >
                                        {{ log.jenis }}
                                    </span>
                                </td>
                                <td class="px-5 py-3 text-center font-semibold text-slate-800">{{ log.qty }}</td>
                                <td class="px-5 py-3 text-slate-600">
                                    {{ log.user?.nama || log.nama_user || 'Sistem' }}
                                </td>
                                <td class="px-5 py-3 text-slate-500">{{ log.keterangan || '-' }}</td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Modal Restock -->
        <div
            v-if="showRestockModal"
            class="fixed inset-0 z-50 bg-slate-900/50 flex items-center justify-center p-4"
        >
            <div class="bg-white rounded-2xl w-full max-w-md shadow-xl overflow-hidden">
                <div class="px-6 py-4 border-b border-slate-100 flex items-center justify-between">
                    <h2 class="text-lg font-bold text-slate-900">Restock Produk</h2>
                    <button @click="showRestockModal = false" class="text-slate-400 hover:text-slate-600 cursor-pointer">
                        <X class="w-5 h-5" />
                    </button>
                </div>
                <form @submit.prevent="submitRestock" class="p-6 space-y-4">
                    <div>
                        <label class="block text-sm font-medium text-slate-700 mb-1">Produk</label>
                        <select
                            v-model="restockForm.id_produk"
                            required
                            class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm focus:outline-none focus:ring-2 focus:ring-rose-500"
                        >
                            <option value="" disabled>Pilih produk</option>
                            <option v-for="p in produk" :key="p.id_produk" :value="p.id_produk">
                                {{ p.kode_sku }} — {{ p.nama_produk }}
                            </option>
                        </select>
                        <p v-if="restockForm.errors.id_produk" class="text-xs text-red-600 mt-1">
                            {{ restockForm.errors.id_produk }}
                        </p>
                    </div>

                    <div>
                        <label class="block text-sm font-medium text-slate-700 mb-1">Gudang Tujuan</label>
                        <select
                            v-model="restockForm.id_gudang"
                            required
                            class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm focus:outline-none focus:ring-2 focus:ring-rose-500"
                        >
                            <option value="" disabled>Pilih gudang</option>
                            <option v-for="g in gudang" :key="g.id_gudang" :value="g.id_gudang">
                                {{ g.nama_gudang }}
                            </option>
                        </select>
                        <p v-if="restockForm.errors.id_gudang" class="text-xs text-red-600 mt-1">
                            {{ restockForm.errors.id_gudang }}
                        </p>
                    </div>

                    <div>
                        <label class="block text-sm font-medium text-slate-700 mb-1">Jumlah Tambah (Qty)</label>
                        <input
                            v-model.number="restockForm.qty"
                            type="number"
                            min="1"
                            required
                            class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm focus:outline-none focus:ring-2 focus:ring-rose-500"
                        />
                        <p v-if="restockForm.errors.qty" class="text-xs text-red-600 mt-1">
                            {{ restockForm.errors.qty }}
                        </p>
                    </div>

                    <div>
                        <label class="block text-sm font-medium text-slate-700 mb-1">Keterangan</label>
                        <input
                            v-model="restockForm.keterangan"
                            type="text"
                            placeholder="Contoh: Restock mingguan dari supplier"
                            class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm focus:outline-none focus:ring-2 focus:ring-rose-500"
                        />
                    </div>

                    <div class="flex justify-end gap-2 pt-2">
                        <button
                            type="button"
                            @click="showRestockModal = false"
                            class="px-4 py-2 rounded-xl border border-slate-300 text-sm cursor-pointer"
                        >
                            Batal
                        </button>
                        <button
                            type="submit"
                            :disabled="restockForm.processing"
                            class="px-4 py-2 rounded-xl bg-rose-600 hover:bg-rose-700 text-white text-sm font-semibold disabled:opacity-60 cursor-pointer"
                        >
                            {{ restockForm.processing ? 'Menyimpan...' : 'Simpan Restock' }}
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </AppLayout>
</template>