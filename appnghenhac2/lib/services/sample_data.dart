import '../models/track.dart';

final sampleTracks = <Track>[
   Track(
    id: '1',
    title: 'KIM PHÚT, KIM GIỜ',
    artist: 'ATSH',
    url: 'assets/music/KIM PHÚT, KIM GIỜ.mp3',
    artwork: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSRV7GNpS7hurI6D7ogN4GaxpfhHguDMDjCfQ&s',
    lyrics: '''
  KIM PHÚT, KIM GIỜ
  Đoạn lời mẫu cho bài KIM PHÚT, KIM GIỜ — thay bằng lời thật nếu có.
  La la la...
  ''',
  ),
  Track(
    id: '2',
    title: 'Chúng Ta Của Hiện Tại',
    artist: 'Sơn Tùng M-TP',
    url: 'assets/music/Chúng Ta Của Hiện Tại.mp3',
    artwork: 'https://image-cdn.nct.vn/song/2024/03/15/4/c/b/d/1710493302970_300.jpg',
  lyrics: '''
Chúng Ta Của Hiện Tại - lời ví dụ
Đây là phần lời demo cho mục đích hiển thị.
''',
  ),
  Track(
    id: '4',
    title: 'Ghé Qua',
    artist: 'Dick x PC x Tofu',
    url: 'assets/music/Ghé Qua.mp3',
    artwork: 'https://image-cdn.nct.vn/song/2023/09/07/0/1/0/6/1694075748403_300.jpg',
  ),
  Track(
    id: '5',
    title: 'Chạy Ngay Đi',
    artist: 'Sơn Tùng M-TP',
    url: 'assets/music/CHẠY NGAY ĐI.mp3',
    artwork: 'https://image-cdn.nct.vn/song/2018/05/12/e/8/6/f/1526059033533_300.jpg',
  ),
  Track(
    id: '6',
    title: 'Em Gì Ơi',
    artist: 'Jack x K-ICM',
    url: 'assets/music/Em Gì Ơi.mp3',
    artwork: 'https://image-cdn.nct.vn/song/2025/03/23/b/3/e/5/1742666043754_300.jpg',
  ),
  Track(
    id: '7',
    title: 'Sóng Gió',
    artist: 'Jack x K-ICM',
    url: 'https://www.bensound.com/bensound-music/bensound-love.mp3',
    artwork: 'https://i.scdn.co/image/ab67616d0000b273b6a442a5dcdf8af09dfe6f62',
  ),
  Track(
    id: '8',
    title: 'Một Ngàn Nỗi Đau',
    artist: 'Văn Mai Hương',
    url: 'https://www.bensound.com/bensound-music/bensound-slowmotion.mp3',
    artwork: 'https://i.scdn.co/image/ab67616d0000b273504c4f198a5ffbb2c6caa06c',
  ),
  Track(
    id: '9',
    title: 'Nơi Này Có Anh',
    artist: 'Sơn Tùng M-TP',
    url: 'https://www.bensound.com/bensound-music/bensound-buddy.mp3',
    artwork: 'https://i.scdn.co/image/ab67616d0000b27331d016ccf8d4e1326ad9a6cc',
  ),
  // V-pop local assets (drop corresponding MP3 files into assets/music/)
  Track(
    id: '10',
    title: 'Lạc Trôi',
    artist: 'Sơn Tùng M-TP',
    url: 'assets/music/Lac Troi - Son Tung.mp3',
    artwork: 'https://i.scdn.co/image/ab67616d0000b273b6a442a5dcdf8af09dfe6f62',
  ),
  Track(
    id: '11',
    title: 'Em Của Ngày Hôm Qua',
    artist: 'Sơn Tùng M-TP',
    url: 'assets/music/Em Cua Ngay Hom Qua - Son Tung.mp3',
    artwork: 'https://i.scdn.co/image/ab67616d0000b27331d016ccf8d4e1326ad9a6cc',
  ),
  Track(
    id: '12',
    title: 'Hơn Cả Yêu',
    artist: 'MIN',
    url: 'assets/music/Hon Ca Yeu - MIN.mp3',
    artwork: 'https://i.scdn.co/image/ab67616d0000b273504c4f198a5ffbb2c6caa06c',
  ),
  Track(
    id: '13',
    title: 'Nơi Em Dừng Chân',
    artist: 'Bích Phương',
    url: 'assets/music/Noi Em Dung Chan - Bich Phuong.mp3',
    artwork: 'https://i.scdn.co/image/ab67616d0000b27375ad9b5c07e3faed9d6f8a54',
  ),
  // Thêm track theo ý bạn
  // 10 bài hát mới được thêm theo yêu cầu
  Track(
    id: '14',
    title: 'Thanh xuân',
    artist: 'Da LAB',
    url: 'https://www.bensound.com/bensound-music/bensound-sunny.mp3',
    artwork: 'https://i.scdn.co/image/ab67616d0000b273d3f1a8a2b6a0a6e5c9f5a2d1',
  ),
  Track(
    id: '15',
    title: 'Về với em',
    artist: 'Quân A.P',
    url: 'https://www.bensound.com/bensound-music/bensound-littleidea.mp3',
    artwork: 'https://i.scdn.co/image/ab67616d0000b273e4a6b0f9a7d7b5e3c9a4f8b2',
  ),
  Track(
    id: '16',
    title: 'Mùa thu đến',
    artist: 'Hòa Minzy',
    url: 'https://www.bensound.com/bensound-music/bensound-tenderness.mp3',
    artwork: 'https://i.scdn.co/image/ab67616d0000b2737b2c3d4e5f6a7b8c9d0e1f2a',
  ),
  Track(
    id: '17',
    title: 'Người âm phủ',
    artist: 'OSAD',
    url: 'https://www.bensound.com/bensound-music/bensound-ukulele.mp3',
    artwork: 'https://i.scdn.co/image/ab67616d0000b2730a1b2c3d4e5f6a7b8c9d0e1b',
  ),
  Track(
    id: '18',
    title: 'Một nhà',
    artist: 'Da LAB',
    url: 'https://www.bensound.com/bensound-music/bensound-jazzyfrenchy.mp3',
    artwork: 'https://i.scdn.co/image/ab67616d0000b2731b2c3d4e5f6a7b8c9d0e1c2d',
  ),
  Track(
    id: '19',
    title: 'Ngày gặp lại',
    artist: 'MONSTAR',
    url: 'https://www.bensound.com/bensound-music/bensound-energy.mp3',
    artwork: 'https://i.scdn.co/image/ab67616d0000b2732c3d4e5f6a7b8c9d0e1c3b4',
  ),
  Track(
    id: '20',
    title: 'Thức giấc',
    artist: 'Vũ.',
    url: 'https://www.bensound.com/bensound-music/bensound-creative-minds.mp3',
    artwork: 'https://i.scdn.co/image/ab67616d0000b2733d4e5f6a7b8c9d0e1c4b5a6',
  ),
  Track(
    id: '21',
    title: 'Có em chờ',
    artist: 'MIN',
    url: 'https://www.bensound.com/bensound-music/bensound-summer.mp3',
    artwork: 'https://i.scdn.co/image/ab67616d0000b2734e5f6a7b8c9d0e1c5b6a7d8',
  ),
  Track(
    id: '22',
    title: 'Bỏ lại',
    artist: 'ERIK',
    url: 'https://www.bensound.com/bensound-music/bensound-scifi.mp3',
    artwork: 'https://i.scdn.co/image/ab67616d0000b2735f6a7b8c9d0e1c6b7a8d9e0',
  ),
  Track(
    id: '23',
    title: 'Còn thương rau đắng mọc sau hè',
    artist: 'Phan Mạnh Quỳnh',
    url: 'https://www.bensound.com/bensound-music/bensound-occasional.mp3',
    artwork: 'https://i.scdn.co/image/ab67616d0000b2736a7b8c9d0e1c7b8a9d0e1f2',
  ),
];
