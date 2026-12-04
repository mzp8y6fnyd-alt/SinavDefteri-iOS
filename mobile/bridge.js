import { Filesystem, Directory, Encoding } from '@capacitor/filesystem';
import { Share } from '@capacitor/share';
window.exportNativeBackup = async (text) => {
  try {
    const file = await Filesystem.writeFile({
      path: 'sinav-defteri-2027.json', data: text,
      directory: Directory.Cache, encoding: Encoding.UTF8
    });
    await Share.share({title: 'Sınav Defteri Yedeği', files: [file.uri]});
  } catch (error) {
    if (!String(error?.message).toLowerCase().includes('cancel')) {
      document.getElementById('message').textContent = 'Yedek paylaşılamadı. Lütfen tekrar deneyin.';
    }
  }
};
