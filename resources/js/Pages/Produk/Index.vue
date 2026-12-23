<script setup>
import { ref, computed } from 'vue';
import { Head, router, useForm, usePage } from '@inertiajs/vue3';
import AppLayout from '@/Layouts/AppLayout.vue';
import { Plus, Search, Pencil, Trash2, X } from 'lucide-vue-next';

const props = defineProps({
  produk: Array,
  kategori: Array,
  pemasok: Array,
  filters: Object,
});

const page = usePage();
const isAdmin = computed(() => page.props.auth?.user?.role === 'admin');

const search = ref(props.filters.search || '');
const idKategori = ref(props.filters.id_kategori || '');
const statusExp = ref(props.filters.status_expired || '');

const applyFilter = () => {
  router.get('/produk', {
    search: search.value || undefined,
    id_kategori: idKategori.value || undefined,
    status_expired: statusExp.value || undefined,
  }, { preserveState: true, replace: true });
};

const showModal = ref(false);
const editingId = ref(null);
const deleteTarget = ref(null);

const form = useForm({
  kode_sku: '',
  id_kategori: '',
  id_pemasok: '',
  nama_produk: '',
  merk: '',
  shade_varian: '',
  no_bpom: '',
  harga: '',
  tanggal_kedaluwarsa: '',
});

const openCreate = () => {
  editingId.value = null;
  form.reset();
  form.clearErrors();
  showModal.value = true;
};

const formatHargaInput = (e) => {
    const raw = String(e.target.value || '').replace(/\D/g, '');
    form.harga = raw ? Number(raw) : '';
};

const hargaDisplay = computed(() => {
    if (form.harga === '' || form.harga === null || form.harga === undefined) return '';
    return Number(form.harga).toLocaleString('id-ID');
});

const openEdit = (item) => {
  editingId.value = item.id_produk;
  form.clearErrors();
  form.kode_sku = item.kode_sku;
  form.id_kategori = item.id_kategori;
  form.id_pemasok = item.id_pemasok;
  form.nama_produk = item.nama_produk;
  form.merk = item.merk;
  form.shade_varian = item.shade_varian || '';
  form.no_bpom = item.no_bpom;
  form.harga = item.harga;
  form.tanggal_kedaluwarsa = item.tanggal_kedaluwarsa;
  showModal.value = true;
};

const submit = () => {
  if (editingId.value) {
    form.put(`/produk/${editingId.value}`, { onSuccess: () => (showModal.value = false) });
  } else {
    form.post('/produk', { onSuccess: () => (showModal.value = false) });
  }
};

const confirmDelete = () => {
  if (!deleteTarget.value) return;
  router.delete(`/produk/${deleteTarget.value.id_produk}`, {
    onFinish: () => (deleteTarget.value = null),
  });
};

const rupiah = (n) => new Intl.NumberFormat('id-ID', { style: 'currency', currency: 'IDR', maximumFractionDigits: 0 }).format(n || 0);
</script>

<template>
  <Head title="Produk Kosmetik" />
  <AppLayout>
    <div class="flex flex-wrap items-center justify-between gap-3">
      <div>
        <h1 class="text-2xl font-bold text-slate-900">Katalog Produk Kosmetik</h1>
        <p class="text-sm text-slate-500">Kelola SKU, varian shade, BPOM, harga, dan masa kedaluwarsa.</p>
      </div>
      <button
        v-if="isAdmin"
        @click="openCreate"
        class="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl bg-rose-600 hover:bg-rose-700 text-white text-sm font-semibold shadow-sm cursor-pointer"
      >
        <Plus class="w-4 h-4" />
        <span>Tambah Produk</span>
      </button>
    </div>

    <!-- Search & Filter -->
    <div class="bg-white p-4 rounded-2xl border border-slate-200 shadow-sm grid grid-cols-1 md:grid-cols-4 gap-3">
      <div class="relative md:col-span-2">
        <Search class="w-4 h-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
        <input
          v-model="search"
          @keyup.enter="applyFilter"
          type="text"
          placeholder="Cari nama produk, SKU, atau merk..."
          class="w-full pl-9 pr-3 py-2 rounded-xl border border-slate-300 text-sm focus:ring-2 focus:ring-rose-500 focus:outline-none"
        />
      </div>
      <select v-model="idKategori" @change="applyFilter" class="px-3 py-2 rounded-xl border border-slate-300 text-sm">
        <option value="">Semua Kategori</option>
        <option v-for="k in kategori" :key="k.id_kategori" :value="k.id_kategori">{{ k.nama_kategori }}</option>
      </select>
      <div class="flex gap-2">
        <select v-model="statusExp" @change="applyFilter" class="flex-1 px-3 py-2 rounded-xl border border-slate-300 text-sm">
          <option value="">Semua Exp</option>
          <option value="aman">Aman</option>
          <option value="hampir">Hampir (&le;30 hari)</option>
          <option value="kedaluwarsa">Kedaluwarsa</option>
        </select>
        <button @click="applyFilter" class="px-4 py-2 rounded-xl bg-slate-900 text-white text-sm font-medium cursor-pointer">
          Cari
        </button>
      </div>
    </div>

    <!-- Table -->
    <div class="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-x-auto">
      <table class="w-full text-sm text-left">
        <thead class="bg-slate-50 text-slate-500 text-xs uppercase">
          <tr>
            <th class="px-4 py-3">SKU</th>
            <th class="px-4 py-3">Produk</th>
            <th class="px-4 py-3">Kategori</th>
            <th class="px-4 py-3">BPOM</th>
            <th class="px-4 py-3 text-right">Harga</th>
            <th class="px-4 py-3 text-right">Stok Total</th>
            <th class="px-4 py-3">Expired</th>
            <th v-if="isAdmin" class="px-4 py-3 text-center">Aksi</th>
          </tr>
        </thead>
        <tbody class="divide-y divide-slate-100">
          <tr v-if="!produk.length">
            <td colspan="8" class="px-4 py-8 text-center text-slate-500">Produk tidak ditemukan.</td>
          </tr>
          <tr v-for="p in produk" :key="p.id_produk" class="hover:bg-slate-50">
            <td class="px-4 py-3 font-mono text-xs font-semibold">{{ p.kode_sku }}</td>
            <td class="px-4 py-3">
              <p class="font-semibold text-slate-800">{{ p.nama_produk }}</p>
              <p class="text-xs text-slate-500">{{ p.merk }} {{ p.shade_varian ? '· ' + p.shade_varian : '' }}</p>
            </td>
            <td class="px-4 py-3">{{ p.kategori?.nama_kategori }}</td>
            <td class="px-4 py-3 text-xs text-slate-600">{{ p.no_bpom }}</td>
            <td class="px-4 py-3 text-right font-medium">{{ rupiah(p.harga) }}</td>
            <td class="px-4 py-3 text-right font-semibold">{{ p.total_stok ?? 0 }}</td>
            <td class="px-4 py-3 text-xs">{{ p.tanggal_kedaluwarsa }}</td>
            <td v-if="isAdmin" class="px-4 py-3">
              <div class="flex items-center justify-center gap-1.5">
                <button @click="openEdit(p)" class="p-1.5 rounded-lg text-amber-600 hover:bg-amber-50 cursor-pointer" title="Edit">
                  <Pencil class="w-4 h-4" />
                </button>
                <button @click="deleteTarget = p" class="p-1.5 rounded-lg text-rose-600 hover:bg-rose-50 cursor-pointer" title="Hapus">
                  <Trash2 class="w-4 h-4" />
                </button>
              </div>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Modal Tambah/Edit -->
    <div v-if="showModal" class="fixed inset-0 z-50 bg-slate-900/50 flex items-center justify-center p-4">
      <div class="bg-white rounded-2xl w-full max-w-xl p-6 shadow-xl">
        <div class="flex items-center justify-between mb-4">
          <h2 class="text-lg font-bold">{{ editingId ? 'Edit Produk' : 'Tambah Produk' }}</h2>
          <button @click="showModal = false" class="p-1 rounded-lg hover:bg-slate-100 cursor-pointer"><X class="w-5 h-5" /></button>
        </div>

        <form @submit.prevent="submit" class="grid grid-cols-1 sm:grid-cols-2 gap-3 text-sm">
          <div>
            <label class="font-medium text-slate-700">Kode SKU *</label>
            <input v-model="form.kode_sku" class="w-full mt-1 px-3 py-2 rounded-xl border border-slate-300" />
            <p v-if="form.errors.kode_sku" class="text-xs text-rose-600 mt-1">{{ form.errors.kode_sku }}</p>
          </div>
          <div>
            <label class="font-medium text-slate-700">Merk *</label>
            <input v-model="form.merk" class="w-full mt-1 px-3 py-2 rounded-xl border border-slate-300" />
            <p v-if="form.errors.merk" class="text-xs text-rose-600 mt-1">{{ form.errors.merk }}</p>
          </div>
          <div class="sm:col-span-2">
            <label class="font-medium text-slate-700">Nama Produk *</label>
            <input v-model="form.nama_produk" class="w-full mt-1 px-3 py-2 rounded-xl border border-slate-300" />
            <p v-if="form.errors.nama_produk" class="text-xs text-rose-600 mt-1">{{ form.errors.nama_produk }}</p>
          </div>
          <div>
            <label class="font-medium text-slate-700">Kategori *</label>
            <select v-model="form.id_kategori" class="w-full mt-1 px-3 py-2 rounded-xl border border-slate-300">
              <option value="">Pilih kategori</option>
              <option v-for="k in kategori" :key="k.id_kategori" :value="k.id_kategori">{{ k.nama_kategori }}</option>
            </select>
            <p v-if="form.errors.id_kategori" class="text-xs text-rose-600 mt-1">{{ form.errors.id_kategori }}</p>
          </div>
          <div>
            <label class="font-medium text-slate-700">Pemasok *</label>
            <select v-model="form.id_pemasok" class="w-full mt-1 px-3 py-2 rounded-xl border border-slate-300">
              <option value="">Pilih pemasok</option>
              <option v-for="pm in pemasok" :key="pm.id_pemasok" :value="pm.id_pemasok">{{ pm.nama_pemasok }}</option>
            </select>
            <p v-if="form.errors.id_pemasok" class="text-xs text-rose-600 mt-1">{{ form.errors.id_pemasok }}</p>
          </div>
          <div>
            <label class="font-medium text-slate-700">Shade / Varian</label>
            <input v-model="form.shade_varian" class="w-full mt-1 px-3 py-2 rounded-xl border border-slate-300" />
          </div>
          <div>
            <label class="font-medium text-slate-700">No. BPOM *</label>
            <input v-model="form.no_bpom" class="w-full mt-1 px-3 py-2 rounded-xl border border-slate-300" />
            <p v-if="form.errors.no_bpom" class="text-xs text-rose-600 mt-1">{{ form.errors.no_bpom }}</p>
          </div>
          <div>
            <label class="font-medium text-slate-700">Harga (Rp) *</label>
            <input
                :value="hargaDisplay"
                @input="formatHargaInput"
                type="text"
                inputmode="numeric"
                placeholder="Contoh: 100.000"
                class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm focus:outline-none focus:ring-2 focus:ring-rose-500" />
            <p v-if="form.errors.harga" class="text-xs text-rose-600 mt-1">{{ form.errors.harga }}</p>
          </div>
          <div>
            <label class="font-medium text-slate-700">Tanggal Kedaluwarsa *</label>
            <input v-model="form.tanggal_kedaluwarsa" type="date" class="w-full mt-1 px-3 py-2 rounded-xl border border-slate-300" />
            <p v-if="form.errors.tanggal_kedaluwarsa" class="text-xs text-rose-600 mt-1">{{ form.errors.tanggal_kedaluwarsa }}</p>
          </div>

          <div class="sm:col-span-2 flex justify-end gap-2 mt-3">
            <button type="button" @click="showModal = false" class="px-4 py-2 rounded-xl border border-slate-300 cursor-pointer">Batal</button>
            <button type="submit" :disabled="form.processing" class="px-4 py-2 rounded-xl bg-rose-600 text-white font-semibold cursor-pointer">
              Simpan
            </button>
          </div>
        </form>
      </div>
    </div>

    <!-- Modal Konfirmasi Hapus -->
    <div v-if="deleteTarget" class="fixed inset-0 z-50 bg-slate-900/50 flex items-center justify-center p-4">
      <div class="bg-white rounded-2xl w-full max-w-sm p-6 shadow-xl">
        <h3 class="text-lg font-bold text-slate-900">Hapus Produk?</h3>
        <p class="text-sm text-slate-600 mt-2">
          Yakin ingin menghapus <strong>{{ deleteTarget.nama_produk }}</strong> ({{ deleteTarget.kode_sku }})?
        </p>
        <div class="flex justify-end gap-2 mt-5">
          <button @click="deleteTarget = null" class="px-4 py-2 rounded-xl border border-slate-300 text-sm cursor-pointer">Batal</button>
          <button @click="confirmDelete" class="px-4 py-2 rounded-xl bg-rose-600 text-white text-sm font-semibold cursor-pointer">Ya, Hapus</button>
        </div>
      </div>
    </div>
  </AppLayout>
</template>