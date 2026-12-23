<script setup>
import { ref } from 'vue';
import { Head, router, useForm } from '@inertiajs/vue3';
import AppLayout from '../../Layouts/AppLayout.vue';
import { Plus, Pencil, Trash2, X } from 'lucide-vue-next';

const props = defineProps({
    items: { type: Array, default: () => [] },
});

const showModal = ref(false);
const editing = ref(null);
const deleteTarget = ref(null);

const form = useForm({
    nama_gudang: '',
    kota: '',
    alamat: '',
});

const openCreate = () => {
    editing.value = null;
    form.clearErrors();
    form.reset();
    showModal.value = true;
};

const openEdit = (item) => {
    editing.value = item;
    form.clearErrors();
    form.nama_gudang = item.nama_gudang || '';
    form.kota = item.kota || '';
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
        form.put(`/gudang/${editing.value.id_gudang}`, opts);
    } else {
        form.post('/gudang', opts);
    }
};

const confirmDelete = () => {
    router.delete(`/gudang/${deleteTarget.value.id_gudang}`, {
        preserveScroll: true,
        onFinish: () => (deleteTarget.value = null),
    });
};
</script>

<template>
    <Head title="Gudang — GlowStore" />

    <AppLayout title="Gudang">
        <div class="space-y-6">
            <div class="flex items-center justify-between gap-4">
                <div>
                    <h1 class="text-2xl font-bold text-slate-900">Master Gudang</h1>
                    <p class="text-sm text-slate-500 mt-1">Kelola lokasi gudang penyimpanan produk.</p>
                </div>
                <button
                    @click="openCreate"
                    class="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl bg-rose-600 hover:bg-rose-700 text-white text-sm font-semibold cursor-pointer"
                >
                    <Plus class="w-4 h-4" />
                    Tambah Gudang
                </button>
            </div>

            <div class="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">
                <div class="overflow-x-auto">
                    <table class="w-full text-sm">
                        <thead class="bg-slate-50 text-slate-500 text-xs uppercase">
                            <tr>
                                <th class="px-5 py-3 text-left font-medium">Nama Gudang</th>
                                <th class="px-5 py-3 text-left font-medium">Kota</th>
                                <th class="px-5 py-3 text-left font-medium">Alamat</th>
                                <th class="px-5 py-3 text-center font-medium w-28">Total Unit</th>
                                <th class="px-5 py-3 text-right font-medium w-28">Aksi</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-slate-100">
                            <tr v-if="!items.length">
                                <td colspan="5" class="px-5 py-8 text-center text-slate-400">Belum ada gudang.</td>
                            </tr>
                            <tr v-for="item in items" :key="item.id_gudang" class="hover:bg-slate-50">
                                <td class="px-5 py-3 font-medium text-slate-900">{{ item.nama_gudang }}</td>
                                <td class="px-5 py-3 text-slate-600">{{ item.kota }}</td>
                                <td class="px-5 py-3 text-slate-500">{{ item.alamat }}</td>
                                <td class="px-5 py-3 text-center font-semibold text-slate-700">
                                    {{ item.total_unit ?? 0 }}
                                </td>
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
                        {{ editing ? 'Edit Gudang' : 'Tambah Gudang' }}
                    </h2>
                    <button @click="showModal = false" class="text-slate-400 hover:text-slate-600 cursor-pointer">
                        <X class="w-5 h-5" />
                    </button>
                </div>
                <form @submit.prevent="submit" class="p-6 space-y-4">
                    <div>
                        <label class="block text-sm font-medium text-slate-700 mb-1">Nama Gudang</label>
                        <input v-model="form.nama_gudang" type="text" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm" />
                    </div>
                    <div>
                        <label class="block text-sm font-medium text-slate-700 mb-1">Kota</label>
                        <input v-model="form.kota" type="text" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm" />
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
                <h2 class="text-lg font-bold text-slate-900">Hapus Gudang?</h2>
                <p class="text-sm text-slate-600 mt-2">Yakin menghapus <strong>{{ deleteTarget.nama_gudang }}</strong>?</p>
                <div class="flex justify-end gap-2 mt-5">
                    <button @click="deleteTarget = null" class="px-4 py-2 rounded-xl border border-slate-300 text-sm cursor-pointer">Batal</button>
                    <button @click="confirmDelete" class="px-4 py-2 rounded-xl bg-rose-600 text-white text-sm font-semibold cursor-pointer">Ya, Hapus</button>
                </div>
            </div>
        </div>
    </AppLayout>
</template>