<script setup>
import { ref, computed } from 'vue';
import { Head, router, useForm } from '@inertiajs/vue3';
import AppLayout from '../../Layouts/AppLayout.vue';
import { Search, Plus, Pencil, Trash2, X } from 'lucide-vue-next';

const props = defineProps({
    items: { type: [Array, Object], default: () => [] },
    filters: { type: Object, default: () => ({}) },
});

const pelangganRows = computed(() =>
    Array.isArray(props.items) ? props.items : props.items?.data || []
);

const search = ref(props.filters.search || '');
const showModal = ref(false);
const editing = ref(null);
const deleteTarget = ref(null);

const form = useForm({
    nama: '',
    email: '',
    telepon: '',
    alamat: '',
});

const applyFilter = () => {
    router.get('/pelanggan', { search: search.value || undefined }, { preserveState: true, replace: true });
};

const openCreate = () => {
    editing.value = null;
    form.clearErrors();
    form.reset();
    showModal.value = true;
};

const openEdit = (item) => {
    editing.value = item;
    form.clearErrors();
    form.nama = item.nama || '';
    form.email = item.email || '';
    form.telepon = item.telepon || '';
    form.alamat = item.alamat || '';
    showModal.value = true;
};

const submit = () => {
    const opts = {
        preserveScroll: true,
        onSuccess: () => {
            showModal.value = false;
            form.reset();
        },
    };
    if (editing.value) {
        form.put(`/pelanggan/${editing.value.id_pelanggan}`, opts);
    } else {
        form.post('/pelanggan', opts);
    }
};

const confirmDelete = () => {
    router.delete(`/pelanggan/${deleteTarget.value.id_pelanggan}`, {
        preserveScroll: true,
        onFinish: () => (deleteTarget.value = null),
    });
};
</script>

<template>
    <Head title="Pelanggan — GlowStore" />

    <AppLayout title="Pelanggan">
        <div class="space-y-6">
            <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
                <div>
                    <h1 class="text-2xl font-bold text-slate-900">Master Pelanggan</h1>
                    <p class="text-sm text-slate-500 mt-1">Kelola data pelanggan GlowStore.</p>
                </div>
                <button
                    @click="openCreate"
                    class="inline-flex items-center justify-center gap-2 px-4 py-2.5 rounded-xl bg-rose-600 hover:bg-rose-700 text-white text-sm font-semibold cursor-pointer"
                >
                    <Plus class="w-4 h-4" />
                    Tambah Pelanggan
                </button>
            </div>

            <form @submit.prevent="applyFilter" class="bg-white p-4 rounded-2xl border border-slate-200 shadow-sm flex gap-3">
                <div class="relative flex-1">
                    <Search class="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
                    <input
                        v-model="search"
                        type="text"
                        placeholder="Cari nama, email, atau telepon pelanggan..."
                        class="w-full pl-10 pr-4 py-2 rounded-xl border border-slate-300 text-sm focus:outline-none focus:ring-2 focus:ring-rose-500"
                    />
                </div>
                <button type="submit" class="px-5 py-2 rounded-xl bg-slate-900 hover:bg-slate-800 text-white text-sm font-semibold cursor-pointer">
                    Cari
                </button>
            </form>

            <div class="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">
                <div class="overflow-x-auto">
                    <table class="w-full text-sm">
                        <thead class="bg-slate-50 text-slate-500 text-xs uppercase">
                            <tr>
                                <th class="px-5 py-3 text-left font-medium">Nama</th>
                                <th class="px-5 py-3 text-left font-medium">Email</th>
                                <th class="px-5 py-3 text-left font-medium">Telepon</th>
                                <th class="px-5 py-3 text-left font-medium">Alamat</th>
                                <th class="px-5 py-3 text-center font-medium w-24">Pesanan</th>
                                <th class="px-5 py-3 text-right font-medium w-28">Aksi</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-slate-100">
                            <tr v-if="!pelangganRows.length">
                                <td colspan="6" class="px-5 py-8 text-center text-slate-400">Pelanggan tidak ditemukan.</td>
                            </tr>
                            <tr v-for="item in pelangganRows" :key="item.id_pelanggan" class="hover:bg-slate-50">
                                <td class="px-5 py-3 font-medium text-slate-900">{{ item.nama }}</td>
                                <td class="px-5 py-3 text-slate-600">{{ item.email }}</td>
                                <td class="px-5 py-3 text-slate-600">{{ item.telepon }}</td>
                                <td class="px-5 py-3 text-slate-500">{{ item.alamat }}</td>
                                <td class="px-5 py-3 text-center text-slate-600">{{ item.pesanan_count ?? 0 }}</td>
                                <td class="px-5 py-3 text-right space-x-1">
                                    <button @click="openEdit(item)" class="p-1.5 rounded-lg text-amber-600 hover:bg-amber-50 cursor-pointer">
                                        <Pencil class="w-4 h-4" />
                                    </button>
                                    <button @click="deleteTarget = item" class="p-1.5 rounded-lg text-rose-600 hover:bg-rose-50 cursor-pointer">
                                        <Trash2 class="w-4 h-4" />
                                    </button>
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <div v-if="showModal" class="fixed inset-0 z-50 bg-slate-900/50 flex items-center justify-center p-4">
            <div class="bg-white rounded-2xl w-full max-w-md shadow-xl overflow-hidden">
                <div class="px-6 py-4 border-b border-slate-100 flex items-center justify-between">
                    <h2 class="text-lg font-bold text-slate-900">
                        {{ editing ? 'Edit Pelanggan' : 'Tambah Pelanggan' }}
                    </h2>
                    <button @click="showModal = false" class="text-slate-400 hover:text-slate-600 cursor-pointer">
                        <X class="w-5 h-5" />
                    </button>
                </div>
                <form @submit.prevent="submit" class="p-6 space-y-4">
                    <div>
                        <label class="block text-sm font-medium text-slate-700 mb-1">Nama</label>
                        <input v-model="form.nama" type="text" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm" />
                    </div>
                    <div>
                        <label class="block text-sm font-medium text-slate-700 mb-1">Email</label>
                        <input v-model="form.email" type="email" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm" />
                        <p v-if="form.errors.email" class="text-xs text-red-600 mt-1">{{ form.errors.email }}</p>
                    </div>
                    <div>
                        <label class="block text-sm font-medium text-slate-700 mb-1">Telepon</label>
                        <input v-model="form.telepon" type="text" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm" />
                    </div>
                    <div>
                        <label class="block text-sm font-medium text-slate-700 mb-1">Alamat</label>
                        <textarea v-model="form.alamat" rows="2" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm"></textarea>
                    </div>
                    <div class="flex justify-end gap-2">
                        <button type="button" @click="showModal = false" class="px-4 py-2 rounded-xl border border-slate-300 text-sm cursor-pointer">Batal</button>
                        <button type="submit" :disabled="form.processing" class="px-4 py-2 rounded-xl bg-rose-600 hover:bg-rose-700 text-white text-sm font-semibold cursor-pointer">Simpan</button>
                    </div>
                </form>
            </div>
        </div>

        <div v-if="deleteTarget" class="fixed inset-0 z-50 bg-slate-900/50 flex items-center justify-center p-4">
            <div class="bg-white rounded-2xl w-full max-w-sm p-6 shadow-xl">
                <h2 class="text-lg font-bold text-slate-900">Hapus Pelanggan?</h2>
                <p class="text-sm text-slate-600 mt-2">Yakin menghapus <strong>{{ deleteTarget.nama }}</strong>?</p>
                <div class="flex justify-end gap-2 mt-5">
                    <button @click="deleteTarget = null" class="px-4 py-2 rounded-xl border border-slate-300 text-sm cursor-pointer">Batal</button>
                    <button @click="confirmDelete" class="px-4 py-2 rounded-xl bg-rose-600 text-white text-sm font-semibold cursor-pointer">Ya, Hapus</button>
                </div>
            </div>
        </div>
    </AppLayout>
</template>