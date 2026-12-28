.pragma library

var climas = ["lluvia", "nieve", "estrellas"];

var respaldo = [
    { origen: "", archivo: "", acento: "#8fe6d0", claro: false, agua: 0 }
];

function catalogo(texto) {
    try {
        var lista = JSON.parse(texto);
        return lista.length > 0 ? lista : respaldo;
    } catch (e) {
        return respaldo;
    }
}

function escena(dato, carpeta, recursos) {
    return {
        origen: dato.origen,
        fuente: dato.archivo ? "file://" + carpeta + "/" + dato.archivo : recursos + "/ciudad.jpg",
        acento: dato.acento,
        claro: dato.claro,
        agua: dato.agua,
        gota: dato.claro ? "#222634" : "#c4e2dc",
        copo: dato.claro ? "#2a2a34" : "#f1f4f6",
        tam: dato.claro ? 0.62 : 0.8
    };
}

function turno(lista, n) {
    var i = lista.length, c = climas.length;
    n = ((Math.floor(n) || 0) % (i * c) + i * c) % (i * c);
    return { dato: lista[n % i], clima: climas[(n % i + Math.floor(n / i)) % c], indice: n };
}

function bloqueo(lista, origen, veces) {
    var dato = lista.find(d => d.origen === origen) || lista[veces % lista.length];
    return { dato: dato, clima: climas[veces % climas.length], indice: veces };
}

function vivo(color) {
    if (color.hslSaturation < 0.08) return "#d9d5e8";
    var s = Math.max(color.hslSaturation, 0.55);
    var l = Math.min(Math.max(color.hslLightness, 0.55), 0.72);
    return Qt.hsla(color.hslHue, s, l, 1);
}

function corta(nombre) {
    if (!nombre) return "";
    if (/latin american|latam/i.test(nombre)) return "LATAM";
    if (/spanish/i.test(nombre)) return "ES";
    if (/english.*\(us/i.test(nombre)) return "US";
    if (/english.*\(uk/i.test(nombre)) return "UK";
    var m = nombre.match(/\(([^)]{1,6})\)/);
    return (m ? m[1] : nombre.slice(0, 3)).toUpperCase();
}
