<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Verifikasi Email - CEMTrack</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #148a2e;
            --success: #15803d;
            --danger: #b91c1c;
            --bg: #f9fafb;
            --text: #111827;
            --text-muted: #6b7280;
        }
        body {
            font-family: 'Inter', sans-serif;
            background-color: var(--bg);
            color: var(--text);
            display: flex;
            align-items: center;
            justify-content: center;
            min-height: 100vh;
            margin: 0;
        }
        .card {
            background: white;
            padding: 2.5rem;
            border-radius: 1rem;
            box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.1), 0 8px 10px -6px rgba(0, 0, 0, 0.1);
            width: 100%;
            max-width: 420px;
            text-align: center;
        }
        .icon {
            width: 64px;
            height: 64px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 1.25rem;
            font-size: 32px;
        }
        .icon-success { background-color: #dcfce7; color: var(--success); }
        .icon-error { background-color: #fee2e2; color: var(--danger); }
        h1 {
            font-size: 1.375rem;
            font-weight: 700;
            margin-bottom: 0.5rem;
        }
        p {
            color: var(--text-muted);
            font-size: 0.9rem;
            margin-bottom: 0;
        }
        .btn {
            display: inline-block;
            margin-top: 1.5rem;
            padding: 0.65rem 1.5rem;
            background-color: var(--primary);
            color: #ffffff !important;
            text-decoration: none;
            border-radius: 0.5rem;
            font-weight: 600;
            font-size: 0.875rem;
        }
    </style>
    @if ($success)
        <meta http-equiv="refresh" content="3;url={{ $loginUrl }}">
    @endif
</head>
<body>
    <div class="card">
        @include('partials.brand')
        @if ($success)
            <div class="icon icon-success">&#10003;</div>
            <h1>Email Berhasil Diverifikasi!</h1>
            <p>{{ $message }}</p>
            <p style="margin-top: 1rem;">Anda akan diarahkan ke halaman login dalam beberapa detik...</p>
            <a href="{{ $loginUrl }}" class="btn">Buka Halaman Login</a>
            <script nonce="{{ $cspNonce ?? '' }}">
                setTimeout(function () {
                    window.location.href = @json($loginUrl);
                }, 3000);
            </script>
        @else
            <div class="icon icon-error">&#10007;</div>
            <h1>Verifikasi Gagal</h1>
            <p>{{ $message }}</p>
        @endif
    </div>
</body>
</html>
