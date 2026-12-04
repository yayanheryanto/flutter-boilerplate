// Data wilayah contoh untuk mock `/regions/*` (bukan data lengkap).
// Struktur: provinsi → kota → kecamatan → kelurahan (+ kode pos).

const List<Map<String, String>> kycMockProvinces = [
  {'id': '31', 'name': 'DKI JAKARTA'},
  {'id': '32', 'name': 'JAWA BARAT'},
  {'id': '36', 'name': 'BANTEN'},
];

/// Key = `province_id`.
const Map<String, List<Map<String, String>>> kycMockCities = {
  '31': [
    {'id': '3171', 'name': 'KOTA JAKARTA SELATAN'},
    {'id': '3173', 'name': 'KOTA JAKARTA PUSAT'},
    {'id': '3174', 'name': 'KOTA JAKARTA BARAT'},
  ],
  '32': [
    {'id': '3273', 'name': 'KOTA BANDUNG'},
    {'id': '3275', 'name': 'KOTA BEKASI'},
  ],
  '36': [
    {'id': '3671', 'name': 'KOTA TANGERANG'},
    {'id': '3674', 'name': 'KOTA TANGERANG SELATAN'},
  ],
};

/// Key = `city_id`.
const Map<String, List<Map<String, String>>> kycMockDistricts = {
  '3171': [
    {'id': '317101', 'name': 'SETIABUDI'},
    {'id': '317102', 'name': 'TEBET'},
  ],
  '3173': [
    {'id': '317301', 'name': 'GAMBIR'},
    {'id': '317302', 'name': 'MENTENG'},
  ],
  '3174': [
    {'id': '317401', 'name': 'KEBON JERUK'},
    {'id': '317402', 'name': 'PALMERAH'},
  ],
  '3273': [
    {'id': '327301', 'name': 'COBLONG'},
    {'id': '327302', 'name': 'SUKAJADI'},
  ],
  '3275': [
    {'id': '327501', 'name': 'BEKASI SELATAN'},
    {'id': '327502', 'name': 'BEKASI BARAT'},
  ],
  '3671': [
    {'id': '367101', 'name': 'TANGERANG'},
    {'id': '367102', 'name': 'CIPONDOH'},
  ],
  '3674': [
    {'id': '367401', 'name': 'SERPONG'},
    {'id': '367402', 'name': 'PONDOK AREN'},
  ],
};

/// Key = `district_id`.
const Map<String, List<Map<String, String>>> kycMockVillages = {
  '317101': [
    {'id': '3171011001', 'name': 'KARET', 'postal_code': '12920'},
    {'id': '3171011002', 'name': 'SETIABUDI', 'postal_code': '12910'},
    {'id': '3171011003', 'name': 'KUNINGAN TIMUR', 'postal_code': '12950'},
  ],
  '317102': [
    {'id': '3171021001', 'name': 'TEBET TIMUR', 'postal_code': '12820'},
    {'id': '3171021002', 'name': 'TEBET BARAT', 'postal_code': '12810'},
    {'id': '3171021003', 'name': 'MANGGARAI', 'postal_code': '12850'},
  ],
  '317301': [
    {'id': '3173011001', 'name': 'GAMBIR', 'postal_code': '10110'},
    {'id': '3173011002', 'name': 'CIDENG', 'postal_code': '10150'},
  ],
  '317302': [
    {'id': '3173021001', 'name': 'MENTENG', 'postal_code': '10310'},
    {'id': '3173021002', 'name': 'GONDANGDIA', 'postal_code': '10350'},
  ],
  '317401': [
    {'id': '3174011001', 'name': 'KEDOYA SELATAN', 'postal_code': '11520'},
    {'id': '3174011002', 'name': 'KEDOYA UTARA', 'postal_code': '11520'},
    {'id': '3174011003', 'name': 'KEBON JERUK', 'postal_code': '11530'},
  ],
  '317402': [
    {'id': '3174021001', 'name': 'PALMERAH', 'postal_code': '11480'},
    {'id': '3174021002', 'name': 'SLIPI', 'postal_code': '11410'},
    {'id': '3174021003', 'name': 'KEMANGGISAN', 'postal_code': '11480'},
  ],
  '327301': [
    {'id': '3273011001', 'name': 'DAGO', 'postal_code': '40135'},
    {'id': '3273011002', 'name': 'SEKELOA', 'postal_code': '40134'},
    {'id': '3273011003', 'name': 'LEBAK GEDE', 'postal_code': '40132'},
  ],
  '327302': [
    {'id': '3273021001', 'name': 'PASTEUR', 'postal_code': '40161'},
    {'id': '3273021002', 'name': 'CIPEDES', 'postal_code': '40162'},
  ],
  '327501': [
    {'id': '3275011001', 'name': 'KAYURINGIN JAYA', 'postal_code': '17144'},
    {'id': '3275011002', 'name': 'MARGAJAYA', 'postal_code': '17141'},
  ],
  '327502': [
    {'id': '3275021001', 'name': 'KRANJI', 'postal_code': '17135'},
    {'id': '3275021002', 'name': 'BINTARA', 'postal_code': '17134'},
  ],
  '367101': [
    {'id': '3671011001', 'name': 'BABAKAN', 'postal_code': '15118'},
    {'id': '3671011002', 'name': 'SUKASARI', 'postal_code': '15118'},
  ],
  '367102': [
    {'id': '3671021001', 'name': 'CIPONDOH', 'postal_code': '15148'},
    {'id': '3671021002', 'name': 'KETAPANG', 'postal_code': '15147'},
  ],
  '367401': [
    {'id': '3674011001', 'name': 'CILENGGANG', 'postal_code': '15310'},
    {'id': '3674011002', 'name': 'RAWA MEKAR JAYA', 'postal_code': '15310'},
  ],
  '367402': [
    {'id': '3674021001', 'name': 'PONDOK KACANG TIMUR', 'postal_code': '15226'},
    {'id': '3674021002', 'name': 'JURANG MANGU BARAT', 'postal_code': '15223'},
  ],
};
