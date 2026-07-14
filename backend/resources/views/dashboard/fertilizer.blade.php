@php $activeMenu = 'fertilizer'; @endphp
@extends('layouts.admin')

@section('title', 'Distribusi Pupuk')

@push('styles')
    <style>
        .select-custom {
            border: 1px solid #d1d5db;
            border-radius: 12px;
            height: 48px;
            padding: 8px 12px;
            width: 100%;
            background-color: #FDFCF8;
            outline: none;
        }
        .select-custom:focus {
            border-color: #0A5C34;
            box-shadow: 0 0 0 2px rgba(10, 92, 52, 0.2);
        }
    </style>
@endpush

@section('content')
<x-page-banner
    title="Distribusi Pupuk"
    subtitle="Kelola dan pantau status penyaluran pupuk berdasarkan laporan kelompok tani"
    image="complementary.webp"
/>

<div class="grid grid-cols-1 sm:grid-cols-4 gap-4 mb-6">
    <div class="bg-white rounded-xl shadow-sm p-5 border-l-4 border-[#0A5C34]">
        <p class="text-sm text-gray-500">Total Desa Terdampak</p>
        <p class="text-3xl font-bold text-hijau-utama">{{ $totalDesaTerdampak }}</p>
    </div>
    <div class="bg-white rounded-xl shadow-sm p-5 border-l-4 border-[#F2C230]">
        <p class="text-sm text-gray-500">Laporan Kelompok Tani</p>
        <p class="text-3xl font-bold text-hijau-utama">{{ $laporanKelompokTani }}</p>
    </div>
    <div class="bg-white rounded-xl shadow-sm p-5 border-l-4 border-[#63A52F]">
        <p class="text-sm text-gray-500">Desa Pelapor Tertinggi</p>
        <p class="text-xl font-bold text-hijau-utama truncate mt-2" title="{{ $desaTertinggiName }}">{{ $desaTertinggiName }}</p>
    </div>
    <div class="bg-white rounded-xl shadow-sm p-5 border-l-4 border-[#0A5C34]">
        <p class="text-sm text-gray-500">Rata-rata Fase Pertanian</p>
        @if($rataFaseText !== '-')
            <p class="text-xl font-bold text-hijau-utama mt-2 truncate" title="{{ $rataFaseText }} {{ $rataFasePersen }}%">
                {{ $rataFaseText }} 
                <span class="text-base text-gray-400 font-semibold ml-1">{{ $rataFasePersen }}%</span>
            </p>
        @else
            <p class="text-xl font-bold text-hijau-utama mt-2">-</p>
        @endif
    </div>
</div>

<div class="bg-white rounded-xl shadow-sm overflow-hidden border border-slate-100 mb-6">
    <div class="px-6 py-4 border-b border-gray-100 flex justify-between items-center">
        <h2 class="font-bold text-hijau-utama text-2xl">Status Distribusi Pupuk</h2>
    </div>
    
    <div class="overflow-x-auto">
        <table class="w-full text-sm">
            <thead class="bg-gray-50 text-gray-600 border-b border-gray-100">
                <tr>
                    <th class="text-left px-6 py-4 font-semibold">Nama Desa</th>
                    <th class="text-left px-6 py-4 font-semibold">Nama Petani</th>
                    <th class="text-left px-6 py-4 font-semibold">Nama Kelompok Tani</th>
                    <th class="text-left px-6 py-4 font-semibold">Fase Pertumbuhan</th>
                    <th class="text-left px-6 py-4 font-semibold">Status</th>
                    <th class="text-center px-6 py-4 font-semibold">Aksi</th>
                </tr>
            </thead>
            <tbody id="distributionTableBody">
                @forelse($plantings as $planting)
                    <tr class="border-b border-gray-50 hover:bg-green-50/30 transition">
                        <td class="px-6 py-4 font-medium text-gray-800">{{ $planting->location_name }}</td>
                        <td class="px-6 py-4 text-gray-600">{{ $planting->user->name ?? '-' }}</td>
                        <td class="px-6 py-4 text-gray-600" id="group-text-{{ $planting->id }}">{{ $planting->user->farmer_group ?? '-' }}</td>
                        <td class="px-6 py-4 text-gray-600">
                            @if($planting->status == 'growing')
                                Pertumbuhan
                            @elseif($planting->status == 'planned')
                                Perencanaan
                            @elseif($planting->status == 'harvested')
                                Panen
                            @else
                                {{ ucfirst($planting->status) }}
                            @endif
                        </td>
                        <td class="px-6 py-4" id="status-container-{{ $planting->id }}">
                            @php
                                $statusColors = [
                                    'Normal' => 'bg-gray-100 text-gray-700 border-gray-200',
                                    'Perlu Monitoring' => 'bg-yellow-100 text-yellow-700 border-yellow-200',
                                    'Dalam Koordinasi' => 'bg-blue-100 text-blue-700 border-blue-200',
                                    'Tahap Penyaluran' => 'bg-purple-100 text-purple-700 border-purple-200',
                                    'Monitoring Selesai' => 'bg-emerald-100 text-emerald-700 border-emerald-200',
                                ];
                                $currentStatus = $planting->fertilizer_status ?? 'Normal';
                                $colorClass = $statusColors[$currentStatus] ?? 'bg-gray-100 text-gray-700 border-gray-200';
                            @endphp
                            <span class="text-xs font-semibold px-3 py-1 rounded-full border {{ $colorClass }}">
                                {{ $currentStatus }}
                            </span>
                        </td>
                        <td class="px-6 py-4 text-center">
                            <button onclick="editFertilizerStatus({{ $planting->id }}, '{{ addslashes($planting->user->farmer_group ?? '') }}', '{{ addslashes($planting->fertilizer_status ?? 'Normal') }}')" class="bg-indigo-50 text-indigo-700 border border-indigo-200 hover:bg-indigo-100 text-xs font-bold px-4 py-2 rounded-full transition active:scale-95 inline-flex items-center gap-1.5">
                                <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.232 5.232l3.536 3.536m-2.036-5.036a2.5 2.5 0 113.536 3.536L6.5 21.036H3v-3.572L16.732 3.732z"></path></svg>
                                Edit
                            </button>
                        </td>
                    </tr>
                @empty
                    <tr><td colspan="6"><x-empty-state message="Tidak ada data lahan dalam fase pertumbuhan." /></td></tr>
                @endforelse
            </tbody>
        </table>
    </div>
</div>

<!-- Modal Edit Status -->
<div id="modalEdit" class="hidden fixed inset-0 z-50 bg-black bg-opacity-50 flex items-center justify-center p-4">
    <div class="bg-white rounded-xl p-6 w-full max-w-md max-h-[90vh] overflow-y-auto">
        <div class="flex justify-between items-center mb-6">
            <h2 class="text-2xl font-bold text-gray-800">Edit Distribusi Pupuk</h2>
            <button type="button" onclick="toggleModal('modalEdit', false)" class="text-gray-400 hover:text-gray-600">
                <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path></svg>
            </button>
        </div>

        <form id="editStatusForm">
            @csrf
            <input type="hidden" id="edit_planting_id">
            
            <div class="mb-4">
                <label class="block text-sm font-medium text-gray-700 mb-2">Nama Kelompok Tani</label>
                <input type="text" id="edit_farmer_group" name="farmer_group" placeholder="Misal: Tani Makmur" class="w-full border border-gray-300 p-3 rounded-xl focus:ring-2 focus:ring-hijau-utama focus:border-hijau-utama outline-none bg-[#FDFCF8]">
            </div>

            <div class="mb-6">
                <label class="block text-sm font-medium text-gray-700 mb-2">Status Distribusi <span class="text-red-500">*</span></label>
                <select id="edit_fertilizer_status" name="fertilizer_status" required class="select-custom">
                    <option value="Normal">Normal</option>
                    <option value="Perlu Monitoring">Perlu Monitoring</option>
                    <option value="Dalam Koordinasi">Dalam Koordinasi</option>
                    <option value="Tahap Penyaluran">Tahap Penyaluran</option>
                    <option value="Monitoring Selesai">Monitoring Selesai</option>
                </select>
            </div>

            <div class="flex justify-end gap-3 mt-2">
                <button type="button" onclick="toggleModal('modalEdit', false)" class="px-5 py-2.5 bg-white border border-gray-300 rounded-full text-gray-700 font-medium hover:bg-gray-50 transition-colors">Batal</button>
                <button type="submit" class="px-5 py-2.5 bg-hijau-utama text-white rounded-full font-medium hover:bg-green-800 transition-colors">Simpan Perubahan</button>
            </div>
        </form>
    </div>
</div>

<script>
    function toggleModal(modalId, show) {
        const modal = document.getElementById(modalId);
        if (show) {
            modal.classList.remove('hidden');
        } else {
            modal.classList.add('hidden');
        }
    }

    function editFertilizerStatus(plantingId, farmerGroup, status) {
        document.getElementById('edit_planting_id').value = plantingId;
        document.getElementById('edit_farmer_group').value = farmerGroup;
        document.getElementById('edit_fertilizer_status').value = status || 'Normal';
        
        toggleModal('modalEdit', true);
    }

    document.getElementById('editStatusForm').addEventListener('submit', async function(e) {
        e.preventDefault();

        const plantingId = document.getElementById('edit_planting_id').value;
        const farmerGroup = document.getElementById('edit_farmer_group').value;
        const fertilizerStatus = document.getElementById('edit_fertilizer_status').value;
        const csrfToken = document.querySelector('input[name="_token"]').value;

        try {
            const response = await fetch(`/dashboard/fertilizer/update/${plantingId}`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                    'X-CSRF-TOKEN': csrfToken,
                    'Accept': 'application/json'
                },
                body: JSON.stringify({
                    farmer_group: farmerGroup,
                    fertilizer_status: fertilizerStatus
                })
            });

            const data = await response.json();

            if (data.success) {
                // Update UI without reload
                document.getElementById(`group-text-${plantingId}`).innerText = farmerGroup || '-';
                
                const statusColors = {
                    'Normal': 'bg-gray-100 text-gray-700 border-gray-200',
                    'Perlu Monitoring': 'bg-yellow-100 text-yellow-700 border-yellow-200',
                    'Dalam Koordinasi': 'bg-blue-100 text-blue-700 border-blue-200',
                    'Tahap Penyaluran': 'bg-purple-100 text-purple-700 border-purple-200',
                    'Monitoring Selesai': 'bg-emerald-100 text-emerald-700 border-emerald-200',
                };
                
                const colorClass = statusColors[fertilizerStatus] || 'bg-gray-100 text-gray-700 border-gray-200';
                
                document.getElementById(`status-container-${plantingId}`).innerHTML = `
                    <span class="text-xs font-semibold px-3 py-1 rounded-full border ${colorClass}">
                        ${fertilizerStatus}
                    </span>
                `;

                // Update the onclick event handler to pass new values
                const btn = document.getElementById(`status-container-${plantingId}`).nextElementSibling.querySelector('button');
                btn.setAttribute('onclick', `editFertilizerStatus(${plantingId}, '${farmerGroup.replace(/'/g, "\\'")}', '${fertilizerStatus}')`);

                toggleModal('modalEdit', false);
            } else {
                alert('Gagal menyimpan perubahan.');
            }
        } catch (error) {
            console.error('Error:', error);
            alert('Terjadi kesalahan jaringan!');
        }
    });
</script>
@endsection
