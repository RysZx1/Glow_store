<script setup>
import { ref } from 'vue';
import { Head, Link, useForm } from '@inertiajs/vue3';
import AppLayout from '../../Layouts/AppLayout.vue';
import { ArrowLeft, CreditCard, Truck, Ban, X } from 'lucide-vue-next';

const props = defineProps({
    pesanan: { type: Object, required: true },
    totalLunas: { type: [Number, String], default: 0 },
    sisaTagihan: { type: [Number, String], default: 0 },
});

const showCancelModal = ref(false);

const payForm = useForm({
    metode_bayar: 'Transfer Bank',
    jumlah_bayar: Number(props.sisaTagihan || 0) > 0 ? Number(props.sisaTagihan) : '',
    status_bayar: 'lunas',
});

const shipForm = useForm({
    kurir: props.pesanan.pengiriman?.kurir || 'JNE Reguler',
    no_resi: props.pesanan.pengiriman?.no_resi || '',
    status_kirim: props.pesanan.pengiriman?.status_kirim || 'diproses',
});

const cancelForm = useForm({
    keterangan: '',
});

const submitPay = () => {
    payForm.post(`/pesanan/${props.pesanan.id_pesanan}/bayar`, {
        preserveScroll: true,
        onSuccess: () => {
            payForm.jumlah_bayar = '';
        },
    });
};

const submitShip = () => {
    shipForm.put(`/pesanan/${props.pesanan.id_pesanan}/pengiriman`, {
        preserveScroll: true,
    });
};

const submitCancel = () => {
    cancelForm.post(`/pesanan/${props.pesanan.id_pesanan}/batal`, {
        preserveScroll: true,
        onSuccess: () => {
            showCancelModal.value = false;
        },
    });
};

const formatRupiah = (val) =>
    new Intl.NumberFormat('id-ID', {
        style: 'currency',
        currency: 'IDR',
        maximumFractionDigits: 0,
    }).format(Number(val || 0));

const badgeStatus = (s) => {
    const val = String(s || '').toLowerCase();
    if (val === 'selesai' || val === 'lunas') return 'bg-emerald-100 text-emerald-700';
    if (val === 'dikirim' || val === 'diproses') return 'bg-sky-100 text-sky-700';
    if (val === 'dibatalkan' || val === 'retur' || val === 'gagal') return 'bg-rose-100 text-rose-700';
    return 'bg-amber-100 text-amber-700';
};
</script>

<template>
    <Head :title="`Detail ${pesanan.kode_pesanan} — GlowStore`" />

    <AppLayout :title="`Pesanan ${pesanan.kode_pesanan}`">
        <div class="space-y-6">
            <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
                <div>
                    <Link
                        href="/pesanan"
                        class="inline-flex items-center gap-1.5 text-sm text-slate-500 hover:text-rose-600 mb-2"
                    >
                        <ArrowLeft class="w-4 h-4" />
                        Kembali ke Pesanan
                    </Link>
                    <div class="flex items-center gap-3">
                        <h1 class="text-2xl font-bold text-slate-900">{{ pesanan.kode_pesanan }}</h1>
                        <span
                            class="px-3 py-1 rounded-full text-xs font-semibold capitalize"
                            :class="badgeStatus(pesanan.status_pesanan)"
                        >
                            {{ pesanan.status_pesanan }}
                        </span>
                    </div>
                </div>
                <button
                    v-if="!['dibatalkan', 'selesai'].includes(pesanan.status_pesanan)"
                    @click="showCancelModal = true"
                    class="inline-flex items-center gap-2 px-4 py-2 rounded-xl border border-rose-200 bg-rose-50 hover:bg-rose-100 text-rose-600 text-sm font-semibold cursor-pointer"
                >
                    <Ban class="w-4 h-4" />
                    Batalkan Pesanan
                </button>
            </div>

            <!-- Info Ringkas -->
            <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
                <div class="bg-white rounded-2xl border border-slate-200 p-5 shadow-sm">
                    <p class="text-xs font-medium text-slate-500 uppercase">Pelanggan</p>
                    <p class="font-bold text-slate-900 mt-1">{{ pesanan.pelanggan?.nama || '-' }}</p>
                    <p class="text-xs text-slate-500 mt-0.5">{{ pesanan.pelanggan?.telepon || '' }}</p>
                </div>
                <div class="bg-white rounded-2xl border border-slate-200 p-5 shadow-sm">
                    <p class="text-xs font-medium text-slate-500 uppercase">Gudang Asal</p>
                    <p class="font-bold text-slate-900 mt-1">{{ pesanan.gudang?.nama_gudang || '-' }}</p>
                    <p class="text-xs text-slate-500 mt-0.5">{{ pesanan.gudang?.kota || '' }}</p>
                </div>
                <div class="bg-white rounded-2xl border border-slate-200 p-5 shadow-sm">
                    <p class="text-xs font-medium text-slate-500 uppercase">Total / Lunas / Sisa</p>
                    <p class="font-bold text-slate-900 mt-1">{{ formatRupiah(pesanan.total_harga) }}</p>
                    <p class="text-xs mt-0.5">
                        <span class="text-emerald-600 font-semibold">Lunas: {{ formatRupiah(totalLunas) }}</span>
                        <span class="text-slate-300 mx-1.5">|</span>
                        <span class="text-amber-600 font-semibold">Sisa: {{ formatRupiah(sisaTagihan) }}</span>
                    </p>
                </div>
            </div>

            <!-- Item Pesanan -->
            <div class="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">
                <div class="px-5 py-4 border-b border-slate-100">
                    <h2 class="font-semibold text-slate-900">Item Produk</h2>
                </div>
                <div class="overflow-x-auto">
                    <table class="w-full text-sm">
                        <thead class="bg-slate-50 text-slate-500 text-xs uppercase">
                            <tr>
                                <th class="px-5 py-3 text-left font-medium">Produk</th>
                                <th class="px-5 py-3 text-center font-medium">Qty</th>
                                <th class="px-5 py-3 text-right font-medium">Harga Satuan</th>
                                <th class="px-5 py-3 text-right font-medium">Subtotal</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-slate-100">
                            <tr v-for="d in pesanan.detail || pesanan.details || []" :key="d.id_detail">
                                <td class="px-5 py-3">
                                    <p class="font-medium text-slate-900">{{ d.produk?.nama_produk || '-' }}</p>
                                    <p class="text-xs text-slate-400">{{ d.produk?.kode_sku || '' }}</p>
                                </td>
                                <td class="px-5 py-3 text-center font-semibold">{{ d.qty }}</td>
                                <td class="px-5 py-3 text-right text-slate-600">{{ formatRupiah(d.harga_satuan) }}</td>
                                <td class="px-5 py-3 text-right font-semibold text-slate-900">
                                    {{ formatRupiah(d.subtotal) }}
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Pembayaran & Pengiriman -->
            <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
                <!-- Pembayaran -->
                <div class="bg-white rounded-2xl border border-slate-200 shadow-sm p-5 space-y-4">
                    <div class="flex items-center gap-2">
                        <CreditCard class="w-4 h-4 text-emerald-600" />
                        <h2 class="font-semibold text-slate-900">Riwayat & Input Pembayaran</h2>
                    </div>

                    <div class="space-y-2">
                        <div
                            v-if="!(pesanan.pembayaran || []).length"
                            class="text-xs text-slate-400 bg-slate-50 rounded-xl p-3"
                        >
                            Belum ada pembayaran tercatat.
                        </div>
                        <div
                            v-for="b in pesanan.pembayaran || []"
                            :key="b.id_pembayaran"
                            class="flex items-center justify-between text-sm bg-slate-50 rounded-xl px-4 py-2.5"
                        >
                            <div>
                                <p class="font-medium text-slate-800">{{ b.metode_bayar }}</p>
                                <p class="text-xs text-slate-400">{{ b.tanggal_bayar || '-' }}</p>
                            </div>
                            <div class="text-right">
                                <p class="font-semibold text-slate-900">{{ formatRupiah(b.jumlah_bayar) }}</p>
                                <span
                                    class="inline-flex px-2 py-0.5 rounded-full text-[11px] font-medium capitalize"
                                    :class="badgeStatus(b.status_bayar)"
                                >
                                    {{ b.status_bayar }}
                                </span>
                            </div>
                        </div>
                    </div>

                    <form
                        v-if="Number(sisaTagihan) > 0 && pesanan.status_pesanan !== 'dibatalkan'"
                        @submit.prevent="submitPay"
                        class="space-y-3 pt-2 border-t border-slate-100"
                    >
                        <div class="grid grid-cols-2 gap-3">
                            <select
                                v-model="payForm.metode_bayar"
                                class="px-3 py-2 rounded-xl border border-slate-300 text-sm"
                            >
                                <option value="Transfer Bank">Transfer Bank</option>
                                <option value="QRIS">QRIS</option>
                                <option value="E-Wallet">E-Wallet</option>
                                <option value="COD">COD</option>
                            </select>
                            <select
                                v-model="payForm.status_bayar"
                                class="px-3 py-2 rounded-xl border border-slate-300 text-sm"
                            >
                                <option value="lunas">Lunas</option>
                                <option value="menunggu">Menunggu</option>
                                <option value="gagal">Gagal</option>
                            </select>
                        </div>
                        <div class="flex gap-2">
                            <input
                                v-model.number="payForm.jumlah_bayar"
                                type="number"
                                min="1"
                                required
                                placeholder="Nominal bayar"
                                class="flex-1 px-3 py-2 rounded-xl border border-slate-300 text-sm"
                            />
                            <button
                                type="submit"
                                :disabled="payForm.processing"
                                class="px-4 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-700 text-white text-sm font-semibold cursor-pointer"
                            >
                                Bayar
                            </button>
                        </div>
                    </form>
                </div>

                <!-- Pengiriman -->
                <div class="bg-white rounded-2xl border border-slate-200 shadow-sm p-5 space-y-4">
                    <div class="flex items-center gap-2">
                        <Truck class="w-4 h-4 text-sky-600" />
                        <h2 class="font-semibold text-slate-900">Status Pengiriman</h2>
                    </div>

                    <form @submit.prevent="submitShip" class="space-y-3">
                        <div>
                            <label class="block text-xs font-medium text-slate-600 mb-1">Kurir</label>
                            <input
                                v-model="shipForm.kurir"
                                type="text"
                                class="w-full px-3 py-2 rounded-xl border border-slate-300 text-sm"
                            />
                        </div>
                        <div>
                            <label class="block text-xs font-medium text-slate-600 mb-1">Nomor Resi</label>
                            <input
                                v-model="shipForm.no_resi"
                                type="text"
                                placeholder="Contoh: JNE123456789"
                                class="w-full px-3 py-2 rounded-xl border border-slate-300 text-sm"
                            />
                        </div>
                        <div>
                            <label class="block text-xs font-medium text-slate-600 mb-1">Status Kirim</label>
                            <select
                                v-model="shipForm.status_kirim"
                                class="w-full px-3 py-2 rounded-xl border border-slate-300 text-sm"
                            >
                                <option value="diproses">Diproses</option>
                                <option value="dikirim">Dikirim</option>
                                <option value="selesai">Selesai</option>
                                <option value="dibatalkan">Dibatalkan</option>
                                <option value="retur">Retur</option>
                            </select>
                        </div>
                        <button
                            type="submit"
                            :disabled="shipForm.processing"
                            class="w-full py-2.5 rounded-xl bg-sky-600 hover:bg-sky-700 text-white text-sm font-semibold cursor-pointer"
                        >
                            Update Pengiriman
                        </button>
                    </form>
                </div>
            </div>
        </div>

        <!-- Modal Batal -->
        <div
            v-if="showCancelModal"
            class="fixed inset-0 z-50 bg-slate-900/50 flex items-center justify-center p-4"
        >
            <div class="bg-white rounded-2xl w-full max-w-md shadow-xl overflow-hidden">
                <div class="px-6 py-4 border-b border-slate-100 flex items-center justify-between">
                    <h2 class="text-lg font-bold text-slate-900">Batalkan Pesanan</h2>
                    <button @click="showCancelModal = false" class="text-slate-400 hover:text-slate-600 cursor-pointer">
                        <X class="w-5 h-5" />
                    </button>
                </div>
                <form @submit.prevent="submitCancel" class="p-6 space-y-4">
                    <p class="text-sm text-slate-600">
                        Membatalkan <strong>{{ pesanan.kode_pesanan }}</strong> akan memanggil
                        <code>sp_batal_pesanan</code> dan mengembalikan stok produk ke gudang.
                    </p>
                    <input
                        v-model="cancelForm.keterangan"
                        type="text"
                        placeholder="Alasan pembatalan"
                        class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm"
                    />
                    <div class="flex justify-end gap-2">
                        <button
                            type="button"
                            @click="showCancelModal = false"
                            class="px-4 py-2 rounded-xl border border-slate-300 text-sm cursor-pointer"
                        >
                            Tutup
                        </button>
                        <button
                            type="submit"
                            :disabled="cancelForm.processing"
                            class="px-4 py-2 rounded-xl bg-rose-600 hover:bg-rose-700 text-white text-sm font-semibold cursor-pointer"
                        >
                            Ya, Batalkan
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </AppLayout>
</template>