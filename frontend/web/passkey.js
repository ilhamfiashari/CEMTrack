/* WebAuthn bridge. The browser prompts for Face ID/Touch ID/PIN itself; CEMTrack
 * only receives public-key credential responses, never biometric data. */
(function () {
  const fromBase64Url = (value) => {
    const pad = '='.repeat((4 - (value.length % 4)) % 4);
    const bytes = atob(value.replace(/-/g, '+').replace(/_/g, '/') + pad);
    return Uint8Array.from(bytes, (char) => char.charCodeAt(0));
  };
  const toBase64Url = (buffer) => {
    const bytes = new Uint8Array(buffer);
    let binary = '';
    for (const byte of bytes) binary += String.fromCharCode(byte);
    return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/g, '');
  };
  const credentialJson = (credential) => {
    const response = credential.response;
    const result = {
      id: credential.id,
      rawId: toBase64Url(credential.rawId),
      type: credential.type,
      response: { clientDataJSON: toBase64Url(response.clientDataJSON) },
    };
    if (response.attestationObject) {
      result.response.attestationObject = toBase64Url(response.attestationObject);
      result.response.transports = response.getTransports ? response.getTransports() : [];
    } else {
      result.response.authenticatorData = toBase64Url(response.authenticatorData);
      result.response.signature = toBase64Url(response.signature);
      result.response.userHandle = response.userHandle ? toBase64Url(response.userHandle) : null;
    }
    return result;
  };
  const creationOptions = (source) => ({
    ...source,
    challenge: fromBase64Url(source.challenge),
    user: { ...source.user, id: fromBase64Url(source.user.id) },
    excludeCredentials: (source.excludeCredentials || []).map((item) => ({ ...item, id: fromBase64Url(item.id) })),
  });
  const requestOptions = (source) => ({
    ...source,
    challenge: fromBase64Url(source.challenge),
    allowCredentials: (source.allowCredentials || []).map((item) => ({ ...item, id: fromBase64Url(item.id) })),
  });

  window.cemTrackPasskeySupported = () => Boolean(window.PublicKeyCredential && navigator.credentials);
  window.cemTrackPasskeyCreate = async (optionsJson) => {
    const credential = await navigator.credentials.create({ publicKey: creationOptions(JSON.parse(optionsJson)) });
    if (!credential) throw new Error('Pembuatan passkey dibatalkan.');
    return JSON.stringify(credentialJson(credential));
  };
  window.cemTrackPasskeyGet = async (optionsJson) => {
    const credential = await navigator.credentials.get({ publicKey: requestOptions(JSON.parse(optionsJson)) });
    if (!credential) throw new Error('Verifikasi passkey dibatalkan.');
    return JSON.stringify(credentialJson(credential));
  };
})();
