@php $activeMenu = 'farmers'; @endphp
@extends('layouts.admin')

@section('title', 'Manajemen Petani')

@section('content')

@if(session('success'))
    <div class="bg-green-100 text-green-700 p-4 rounded-lg mb-4">{{ session('success') }}</div>
@endif

<x-page-banner title="Manajemen Petani" subtitle="Kelola data petani terdaftar di wilayah Karawang" image="Farmers harvesting rice in Vietnam_.jpeg" />




<div class="bg-white rounded-xl shadow-sm overflow-hidden p-6 border border-slate-100">
    <div class="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-6 mt-2">
        <div>
            <h2 class="text-xl font-bold text-slate-800">Daftar Petani & Kelompok Tani</h2>
            <p class="text-sm text-slate-500 font-medium" id="farmerCount">{{ $totalFarmersCount }} pengguna terdaftar</p>
        </div>
       
        <div class="flex items-center gap-3 w-full sm:w-auto">
            <input type="text" id="searchInput" placeholder="Cari nama atau desa..." 
                   class="border border-slate-200 rounded-full px-5 py-2.5 w-full sm:w-64 focus:ring-2 focus:ring-green-600 outline-none transition text-sm">
        </div>
    </div>

    <!-- Tabs -->
    <div class="flex border-b border-gray-200 mb-6">
        <button id="tab-petani" class="tab-btn active px-6 py-3 font-semibold text-sm border-b-2 border-emerald-600 text-emerald-600 focus:outline-none">
            Petani Biasa
        </button>
        <button id="tab-kelompok" class="tab-btn px-6 py-3 font-semibold text-sm border-b-2 border-transparent text-gray-500 hover:text-gray-700 focus:outline-none">
            Kelompok Tani / Distributor
        </button>
    </div>

    <!-- Table Petani -->
    <div id="content-petani" class="tab-content">
        <div class="overflow-x-auto">
            <table class="w-full text-sm">
                <thead class="bg-slate-50 text-slate-600 uppercase text-[11px] tracking-wider font-semibold border-b border-slate-100">
                    <tr>
                        <th class="px-6 py-4 text-left">Nama</th>
                        <th class="px-6 py-4 text-left">NIK</th>
                        <th class="px-6 py-4 text-left">Telepon</th>
                        <th class="px-6 py-4 text-left">Desa</th>
                        <th class="px-6 py-4 text-left">Kelompok Tani</th>
                        <th class="px-6 py-4 text-left">Lahan</th>
                        <th class="px-6 py-4 text-left">Status</th>
                        <th class="px-6 py-4 text-center">Aksi</th>
                    </tr>
                </thead>
                <tbody id="petaniTableBody" class="divide-y divide-slate-100">
                    @foreach($petani as $farmer)
                        @include('dashboard.farmers.partials.farmer-row', ['farmer' => $farmer])
                    @endforeach
                </tbody>
            </table>
        </div>
    </div>

    <!-- Table Kelompok Tani -->
    <div id="content-kelompok" class="tab-content hidden">
        <div class="overflow-x-auto">
            <table class="w-full text-sm">
                <thead class="bg-slate-50 text-slate-600 uppercase text-[11px] tracking-wider font-semibold border-b border-slate-100">
                    <tr>
                        <th class="px-6 py-4 text-left">Nama Pendaftar</th>
                        <th class="px-6 py-4 text-left">Nama Kios / Distributor</th>
                        <th class="px-6 py-4 text-left">NIK</th>
                        <th class="px-6 py-4 text-left">Telepon</th>
                        <th class="px-6 py-4 text-left">Desa Operasional</th>
                        <th class="px-6 py-4 text-left">Total Anggota</th>
                        <th class="px-6 py-4 text-left">Status</th>
                        <th class="px-6 py-4 text-center">Aksi</th>
                    </tr>
                </thead>
                <tbody id="kelompokTableBody" class="divide-y divide-slate-100">
                    @foreach($kelompokTani as $farmer)
                        @include('dashboard.farmers.partials.farmer-row', ['farmer' => $farmer, 'isKelompok' => true])
                    @endforeach
                </tbody>
            </table>
        </div>
    </div>
</div>

<!-- Modal Perizinan & Berkas -->
<div id="modalPerizinan" class="hidden fixed inset-0 z-50 bg-black bg-opacity-50 flex items-center justify-center p-4">
    <div class="bg-white rounded-xl p-6 w-full max-w-lg max-h-[90vh] overflow-y-auto shadow-xl">
        <div class="flex justify-between items-center mb-4">
            <h2 class="text-xl font-bold flex items-center gap-2 text-slate-800">
                <svg class="w-6 h-6 text-emerald-600" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z"></path></svg>
                Perizinan & Berkas Petani
            </h2>
            <button type="button" onclick="toggleModal('modalPerizinan', false)" class="text-gray-400 hover:text-gray-600">
                <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path></svg>
            </button>
        </div>
        
        <div class="space-y-4">
            <div>
                <span class="text-xs font-semibold text-slate-400 block uppercase">Nama Petani</span>
                <span id="perizinan_name" class="text-base font-bold text-slate-800">-</span>
            </div>
            <div>
                <span class="text-xs font-semibold text-slate-400 block uppercase">Desa</span>
                <span id="perizinan_village" class="text-sm font-medium text-slate-700">-</span>
            </div>
            <div>
                <span class="text-xs font-semibold text-slate-400 block uppercase">Status</span>
                <span id="perizinan_status" class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium mt-1">-</span>
            </div>
            
            <div class="border-t border-slate-100 pt-4">
                <h3 class="text-xs font-bold text-slate-500 mb-3 uppercase tracking-wider">Berkas Pendaftaran</h3>
                <div class="grid grid-cols-2 gap-4">
                    <div>
                        <span class="text-xs font-medium text-slate-500 block mb-2">Foto Diri</span>
                        <div class="border border-slate-100 rounded-lg overflow-hidden bg-slate-50 aspect-video flex items-center justify-center relative group">
                            <img id="perizinan_photo_img" src="" alt="Foto Diri" class="w-full h-full object-cover hidden">
                            <span id="perizinan_photo_none" class="text-xs text-slate-400">Tidak ada</span>
                            <a id="perizinan_photo_link" href="#" target="_blank" class="absolute inset-0 bg-black bg-opacity-50 opacity-0 group-hover:opacity-100 transition-opacity flex items-center justify-center text-white text-xs font-semibold rounded-lg">Buka File</a>
                        </div>
                    </div>
                    <div>
                        <span class="text-xs font-medium text-slate-500 block mb-2">Berkas Pendukung</span>
                        <div class="border border-slate-100 rounded-lg overflow-hidden bg-slate-50 aspect-video flex items-center justify-center relative group">
                            <img id="perizinan_doc_img" src="" alt="Berkas Pendukung" class="w-full h-full object-cover hidden">
                            <span id="perizinan_doc_none" class="text-xs text-slate-400">Tidak ada</span>
                            <a id="perizinan_doc_link" href="#" target="_blank" class="absolute inset-0 bg-black bg-opacity-50 opacity-0 group-hover:opacity-100 transition-opacity flex items-center justify-center text-white text-xs font-semibold rounded-lg">Buka File</a>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- Actions Block -->
            <div id="perizinan_actions" class="border-t border-slate-100 pt-4 flex gap-3 justify-end hidden">
                <form id="perizinan_reject_form" method="POST">
                    @csrf
                    <button type="submit" class="px-5 py-2 bg-red-50 text-red-600 border border-red-100 rounded-full font-bold hover:bg-red-100 transition text-sm">Tolak</button>
                </form>
                <form id="perizinan_approve_form" method="POST">
                    @csrf
                    <button type="submit" class="px-5 py-2 bg-emerald-600 text-white rounded-full font-bold hover:bg-emerald-700 transition text-sm">Setujui (ACC)</button>
                </form>
            </div>
        </div>
    </div>
</div>

<div id="modalEdit" class="hidden fixed inset-0 z-50 bg-black bg-opacity-50 flex items-center justify-center p-4">
    <div class="bg-white rounded-xl p-6 w-full max-w-2xl max-h-[90vh] overflow-y-auto">
        <div class="flex justify-between items-center mb-1">
            <h2 class="text-xl font-bold">
                Edit Data Petani
            </h2>
            <button type="button" onclick="toggleModal('modalEdit', false)" class="text-gray-400 hover:text-gray-600">
                <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path></svg>
            </button>
        </div>
        <p class="text-gray-500 text-sm mb-6">Perbarui data petani yang terdaftar di sistem PADIKU.</p>

        <form id="editFarmerForm" enctype="multipart/form-data">
            @csrf
            @method('PUT')
            <input type="hidden" id="edit_farmer_id" name="farmer_id">
            <div class="mb-6">
                <h3 class="text-xs font-bold text-hijau-utama mb-3 tracking-wider">DATA DIRI</h3>
                <div class="grid grid-cols-2 gap-4">
                    <div>
                        <label class="block text-xs font-medium text-gray-700 mb-1">Nama Lengkap <span class="text-red-500">*</span></label>
                        <input type="text" id="edit_name" name="name" required class="border border-gray-300 p-2 rounded-lg w-full focus:ring-1 focus:ring-hijau-utama outline-none">
                    </div>
                    <div>
                        <label class="block text-xs font-medium text-gray-700 mb-1">NIK (16 digit) <span class="text-red-500">*</span></label>
                        <input type="text" id="edit_nik" name="nik" required class="border border-gray-300 p-2 rounded-lg w-full focus:ring-1 focus:ring-hijau-utama outline-none">
                    </div>
                    <div>
                        <label class="block text-xs font-medium text-gray-700 mb-1">Status Petani <span class="text-red-500">*</span></label>
                        <select id="edit_farmer_type" name="farmer_type" required class="border border-gray-300 p-2 rounded-lg w-full focus:ring-1 focus:ring-hijau-utama outline-none bg-white">
                            <option value="pemilik">Pemilik Lahan</option>
                            <option value="penggarap">Petani Penggarap</option>
                        </select>
                    </div>
                    <div>
                        <label class="block text-xs font-medium text-gray-700 mb-1">Nomor Telepon <span class="text-red-500">*</span></label>
                        <input type="text" id="edit_phone" name="phone" required class="border border-gray-300 p-2 rounded-lg w-full focus:ring-1 focus:ring-hijau-utama outline-none">
                    </div>
                </div>
            </div>





            <div class="flex justify-end gap-3 mt-4 pt-4 border-t">
                <button type="button" onclick="toggleModal('modalEdit', false)" class="px-6 py-2 bg-white border border-gray-300 rounded-full text-gray-700 font-medium hover:bg-gray-50 transition-colors">Batal</button>
                <button type="submit" class="px-6 py-2 bg-emerald-600 text-white rounded-full font-medium hover:bg-emerald-700 transition-colors">Simpan Perubahan</button>
            </div>
        </form>
    </div>
</div>

<script>
    let allFarmers = [...@json($petani), ...@json($kelompokTani)];

    // Tab logic
    document.getElementById('tab-petani').addEventListener('click', function() {
        this.classList.add('border-emerald-600', 'text-emerald-600');
        this.classList.remove('border-transparent', 'text-gray-500');
        
        const tabKelompok = document.getElementById('tab-kelompok');
        tabKelompok.classList.remove('border-emerald-600', 'text-emerald-600');
        tabKelompok.classList.add('border-transparent', 'text-gray-500');
        
        document.getElementById('content-petani').classList.remove('hidden');
        document.getElementById('content-kelompok').classList.add('hidden');
    });

    document.getElementById('tab-kelompok').addEventListener('click', function() {
        this.classList.add('border-emerald-600', 'text-emerald-600');
        this.classList.remove('border-transparent', 'text-gray-500');
        
        const tabPetani = document.getElementById('tab-petani');
        tabPetani.classList.remove('border-emerald-600', 'text-emerald-600');
        tabPetani.classList.add('border-transparent', 'text-gray-500');
        
        document.getElementById('content-kelompok').classList.remove('hidden');
        document.getElementById('content-petani').classList.add('hidden');
    });


    function toggleModal(modalId, show) {
        const modal = document.getElementById(modalId);
        if (show) {
            modal.classList.remove('hidden');
        } else {
            modal.classList.add('hidden');
        }
    }

    function openPerizinanModalById(farmerId) {
        const farmer = allFarmers.find(f => f.id === farmerId);
        if (farmer) {
            openPerizinanModal(farmer);
        }
    }

    function openPerizinanModal(farmer) {
        document.getElementById('perizinan_name').textContent = farmer.name;
        document.getElementById('perizinan_village').textContent = farmer.village || '-';
        
        const statusBadge = document.getElementById('perizinan_status');
        statusBadge.textContent = getStatusLabelText(farmer.status);
        statusBadge.className = 'inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ' + getStatusBadgeClass(farmer.status) + ' mt-1';
        
        // Foto Diri
        const photoImg = document.getElementById('perizinan_photo_img');
        const photoNone = document.getElementById('perizinan_photo_none');
        const photoLink = document.getElementById('perizinan_photo_link');
        
        if (farmer.profile_photo_path) {
            photoImg.src = `/storage/${farmer.profile_photo_path}`;
            photoImg.classList.remove('hidden');
            photoNone.classList.add('hidden');
            photoLink.href = `/storage/${farmer.profile_photo_path}`;
            photoLink.classList.remove('hidden');
        } else {
            photoImg.classList.add('hidden');
            photoNone.classList.remove('hidden');
            photoLink.classList.add('hidden');
        }
        
        // Berkas Pendukung
        const docImg = document.getElementById('perizinan_doc_img');
        const docNone = document.getElementById('perizinan_doc_none');
        const docLink = document.getElementById('perizinan_doc_link');
        
        if (farmer.document_path) {
            const parts = farmer.document_path.split('.');
            const ext = parts[parts.length - 1] || '';
            const isImage = ['jpg', 'jpeg', 'png', 'gif'].includes(ext.toLowerCase());
            
            if (isImage) {
                docImg.src = `/storage/${farmer.document_path}`;
                docImg.classList.remove('hidden');
            } else {
                docImg.classList.add('hidden');
            }
            docNone.classList.add('hidden');
            docLink.href = `/storage/${farmer.document_path}`;
            docLink.classList.remove('hidden');
        } else {
            docImg.classList.add('hidden');
            docNone.classList.remove('hidden');
            docLink.classList.add('hidden');
        }
        
        // Actions
        const actionsDiv = document.getElementById('perizinan_actions');
        if (farmer.status === 'pending') {
            actionsDiv.classList.remove('hidden');
            document.getElementById('perizinan_approve_form').action = `/dashboard/farmers/${farmer.id}/approve`;
            document.getElementById('perizinan_reject_form').action = `/dashboard/farmers/${farmer.id}/reject`;
        } else {
            actionsDiv.classList.add('hidden');
        }
        
        toggleModal('modalPerizinan', true);
    }
    
    function getStatusLabelText(status) {
        if (status === 'pending') return 'Menunggu Persetujuan';
        if (status === 'rejected') return 'Ditolak';
        return 'Disetujui';
    }
    
    function getStatusBadgeClass(status) {
        if (status === 'pending') return 'bg-amber-100 text-amber-800 border border-amber-200';
        if (status === 'rejected') return 'bg-red-100 text-red-800 border border-red-200';
        return 'bg-emerald-100 text-emerald-800 border border-emerald-200';
    }

    function getFarmerStatusClass(farmer) {
        if (farmer.status === 'pending') return 'bg-amber-100 text-amber-700 border-amber-200';
        if (farmer.status === 'rejected') return 'bg-red-100 text-red-700 border-red-200';
        
        const planting = farmer.plantings && farmer.plantings.length > 0 ? farmer.plantings[0] : null;
        const status = planting ? planting.status : 'planted';
        if (status === 'persiapan') return 'bg-yellow-100 text-yellow-700 border-yellow-200';
        if (status === 'harvested') return 'bg-blue-100 text-blue-700 border-blue-200';
        return 'bg-green-100 text-green-700 border-green-200';
    }

    function getFarmerStatusText(farmer) {
        if (farmer.status === 'pending') return 'Menunggu Persetujuan';
        if (farmer.status === 'rejected') return 'Ditolak';
        
        const planting = farmer.plantings && farmer.plantings.length > 0 ? farmer.plantings[0] : null;
        const status = planting ? planting.status : 'planted';
        if (status === 'persiapan') return 'Persiapan';
        if (status === 'harvested') return 'Sudah Panen';
        return 'Aktif Tanam';
    }

    function getStatusDotColor(status) {
        if (status === 'pending') return 'bg-amber-500';
        if (status === 'rejected') return 'bg-red-500';
        return 'bg-emerald-500';
    }

    function renderFarmerRow(farmer) {
        const area = farmer.plantings_sum_area_hectares || 0;

        let photoHtml = '';
        if (farmer.profile_photo_path) {
            photoHtml = `<img src="{{ asset('storage/') }}/${farmer.profile_photo_path}" alt="Foto ${farmer.name}" class="w-8 h-8 rounded-full object-cover">`;
        } else {
            photoHtml = `<div class="w-8 h-8 rounded-full bg-green-100 text-green-700 flex items-center justify-center font-bold">${farmer.name.charAt(0).toUpperCase()}</div>`;
        }

        let kelompokTaniBadge = farmer.user_type === 'kelompok_tani' ? '<span class="absolute -bottom-1.5 -right-1.5 w-5 h-5 bg-emerald-500 border-2 border-white rounded-full flex items-center justify-center text-[7px] font-bold text-white shadow-sm" title="Kelompok Tani">KT</span>' : '';
        let finalPhotoHtml = `<div class="relative inline-block shrink-0">${photoHtml}${kelompokTaniBadge}</div>`;

        return `
            <tr class="farmer-row hover:bg-gray-50" data-name="${farmer.name.toLowerCase()}" data-district="${(farmer.village || '').toLowerCase()}" data-id="${farmer.id}">
                <td class="px-6 py-4 flex items-center gap-3">
                    ${finalPhotoHtml}
                    <span class="font-medium text-gray-900">${farmer.name}</span>
                </td>
                <td class="px-6 py-4 text-gray-600">${farmer.nik || '-'}</td>
                <td class="px-6 py-4 text-gray-600">${farmer.phone}</td>
                <td class="px-6 py-4">
                    <span class="text-gray-900 font-medium">${farmer.village || '-'}</span>
                </td>
                <td class="px-6 py-4 font-semibold">${area} Ha</td>
                <td class="px-6 py-4">
                    <span class="bg-indigo-50 text-indigo-700 border border-indigo-200 px-3 py-1 rounded-full text-xs font-semibold whitespace-nowrap inline-flex">${farmer.farmer_type === 'penggarap' ? 'Petani Penggarap' : 'Pemilik Lahan'}</span>
                </td>
                <td class="px-6 py-4">
                    <div class="flex justify-center items-center gap-2">
                        ${farmer.status === 'pending' ? `
                            <button onclick="openPerizinanModalById(${farmer.id})" class="bg-emerald-50 text-emerald-600 px-3 py-1 rounded-lg border border-emerald-200 hover:bg-emerald-100 transition text-xs font-semibold">Perizinan</button>
                        ` : (farmer.status === 'rejected' ? `
                            <button onclick="deleteFarmer(event, ${farmer.id})" class="bg-red-50 text-red-600 px-3 py-1 rounded-lg border border-red-100 hover:bg-red-100 transition text-xs font-semibold">Hapus</button>
                        ` : `
                            <button onclick="openEditModal(${farmer.id})" class="bg-orange-50 text-orange-600 px-3 py-1 rounded-lg border border-orange-200 hover:bg-orange-100 transition text-xs font-semibold">Edit</button>
                            <button onclick="deleteFarmer(event, ${farmer.id})" class="bg-red-50 text-red-600 px-3 py-1 rounded-lg border border-red-100 hover:bg-red-100 transition text-xs font-semibold">Hapus</button>
                        `)}
                    </div>
                </td>
            </tr>
        `;
    }

    function updateFarmerCount() {
        const visibleRows = document.querySelectorAll('.farmer-row:not([style*="display: none"])');
        document.getElementById('farmerCount').textContent = `${visibleRows.length} petani terdaftar`;
    }

    const searchInput = document.getElementById('searchInput');
    searchInput.addEventListener('input', function() {
        const searchTerm = this.value.toLowerCase();
        document.querySelectorAll('.farmer-row').forEach(row => {
            const name = row.dataset.name;
            const district = row.dataset.district;
            if (name.includes(searchTerm) || district.includes(searchTerm)) {
                row.style.display = '';
            } else {
                row.style.display = 'none';
            }
        });
        updateFarmerCount();
    });

    async function openEditModal(farmerId) {
        try {
            const response = await fetch(`/dashboard/farmers/${farmerId}/edit`);
            const farmer = await response.json();

            document.getElementById('edit_farmer_id').value = farmer.id;
            document.getElementById('edit_name').value = farmer.name;
            document.getElementById('edit_nik').value = farmer.nik;
            document.getElementById('edit_farmer_type').value = farmer.farmer_type || 'pemilik';
            document.getElementById('edit_phone').value = farmer.phone;

            toggleModal('modalEdit', true);
        } catch (error) {
            console.error('Error fetching farmer data:', error);
            alert('Gagal memuat data petani');
        }
    }

    document.getElementById('editFarmerForm').addEventListener('submit', async function(e) {
        e.preventDefault();
        const farmerId = document.getElementById('edit_farmer_id').value;
        const formData = new FormData(this);
        formData.append('_method', 'PUT');
        
        const submitBtn = this.querySelector('button[type="submit"]');
        submitBtn.disabled = true;
        submitBtn.textContent = 'Menyimpan...';

        try {
            const response = await fetch(`/dashboard/farmers/${farmerId}`, {
                method: 'POST',
                headers: {
                    'X-CSRF-TOKEN': this.querySelector('input[name="_token"]').value,
                    'Accept': 'application/json'
                },
                body: formData
            });
            const data = await response.json();
            
            if (data.success) {
                const index = allFarmers.findIndex(f => f.id === data.farmer.id);
                if (index !== -1) {
                    allFarmers[index] = data.farmer;
                }
                const oldRow = document.querySelector(`.farmer-row[data-id="${farmerId}"]`);
                if (oldRow) {
                    oldRow.outerHTML = renderFarmerRow(data.farmer);
                }
                toggleModal('modalEdit', false);
            } else {
                if (data.errors) {
                    const errorMessages = Object.values(data.errors).flat().join('\\n');
                    alert('Gagal menyimpan data:\\n' + errorMessages);
                } else {
                    alert('Gagal memperbarui data petani: ' + (data.message || 'Error tidak diketahui'));
                }
            }
        } catch (error) {
            console.error('Error:', error);
            alert('Gagal memperbarui data petani');
        } finally {
            submitBtn.disabled = false;
            submitBtn.textContent = 'Simpan Perubahan';
        }
    });

    async function deleteFarmer(event, farmerId) {
        event.preventDefault();
        if (!confirm('Yakin ingin menghapus data petani ini?')) {
            return;
        }
        
        try {
            const response = await fetch(`/dashboard/farmers/${farmerId}`, {
                method: 'DELETE',
                headers: {
                    'X-CSRF-TOKEN': '{{ csrf_token() }}',
                    'Accept': 'application/json',
                    'Content-Type': 'application/json'
                }
            });

            const data = await response.json();
            
            if (data.success) {
                allFarmers = allFarmers.filter(f => f.id !== farmerId);
                const row = document.querySelector(`.farmer-row[data-id="${farmerId}"]`);
                if (row) {
                    row.remove();
                }
                updateFarmerCount();
                alert('Petani berhasil dihapus!');
            } else {
                alert('Gagal menghapus petani');
            }
        } catch (error) {
            console.error('Error:', error);
            alert('Gagal menghapus petani');
        }
    }
</script>

@endsection
