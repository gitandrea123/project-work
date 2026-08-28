# Normalizzazione e scelte progettuali

Lo schema separa le principali entità informative: organizzazione, asset, servizi, fornitori e contatti. Le relazioni molti-a-molti sono gestite con tabelle associative dedicate.

La struttura è progettata in terza forma normale. Ogni tabella contiene attributi che dipendono dalla propria chiave e i dati descrittivi riutilizzabili non sono duplicati nelle relazioni. Il tipo di asset è separato in `asset_type`; i fornitori sono registrati una sola volta e collegati ai servizi con `service_supplier`; le responsabilità sono gestite separatamente per asset e servizi.

Il modello usa identificativi numerici interni e codici leggibili come `A-001`, `S-001` e `SUP-001`. I codici facilitano import, export e controllo manuale senza usare i nomi come chiavi.

Per lo storico è stato scelto un `audit_log` generico in JSONB. Le tabelle principali hanno anche un numero di versione incrementato a ogni modifica. Questa soluzione evita una tabella storica separata per ogni entità e conserva il valore precedente e quello successivo alla modifica. Il compromesso è che le interrogazioni storiche richiedono l'uso dei campi JSONB.

La view `vw_acn_profile_export` produce un formato tabellare semplice da esportare in CSV. Le dipendenze da fornitori e i punti di contatto sono aggregati per servizio per limitare la duplicazione delle righe.
