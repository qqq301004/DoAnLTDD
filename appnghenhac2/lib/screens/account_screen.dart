import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Tài khoản', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black, Color(0xFF1E1E2C)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: auth.isAuthenticated
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Avatar
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.white12,
                        backgroundImage: auth.currentUserPhotoUrl != null
                            ? NetworkImage(auth.currentUserPhotoUrl!)
                            : null,
                        child: auth.currentUserPhotoUrl == null
                            ? const Icon(Icons.account_circle,
                                size: 80, color: Colors.purpleAccent)
                            : null,
                      ),
                      const SizedBox(height: 16),

                      // Tên & email
                      Text(
                        auth.currentUserDisplayName ??
                            auth.currentUserEmail ??
                            'Người dùng',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (auth.currentUserEmail != null)
                        Text(
                          auth.currentUserEmail!,
                          style: const TextStyle(color: Colors.white60),
                        ),
                      const SizedBox(height: 30),

                      // Các nút chức năng
                      _buildOptionTile(
                        icon: Icons.favorite,
                        title: 'Nhạc yêu thích',
                        onTap: () => Navigator.pushNamed(context, '/favorites'),
                      ),
                      _buildOptionTile(
                        icon: Icons.library_music,
                        title: 'Quản lý playlist',
                        onTap: () => Navigator.pushNamed(context, '/playlists_manager'),
                      ),
                      
                      _buildOptionTile(
                        icon: Icons.edit,
                        title: 'Chỉnh sửa hồ sơ',
                        onTap: () => Navigator.pushNamed(context, '/edit_profile'),
                      ),
                      _buildOptionTile(
                        icon: Icons.logout,
                        title: 'Đăng xuất',
                        color: Colors.redAccent,
                        onTap: _loading
                            ? null
                            : () async {
                                setState(() => _loading = true);
                                await auth.logout();
                                setState(() => _loading = false);
                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Đã đăng xuất')),
                                );
                              },
                      ),
                    ],
                  )
                : _buildGuestSection(context),
          ),
        ),
      ),
    );
  }

  /// Widget hiển thị khi chưa đăng nhập
  Widget _buildGuestSection(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.person_outline,
            size: 90, color: Colors.purpleAccent),
        const SizedBox(height: 20),
        const Text('Bạn chưa đăng nhập',
            style: TextStyle(fontSize: 18, color: Colors.white)),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () => Navigator.pushNamed(context, '/login'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.purpleAccent,
            minimumSize: const Size.fromHeight(45),
          ),
          child: const Text('Đăng nhập'),
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: () => Navigator.pushNamed(context, '/register'),
          child: const Text('Tạo tài khoản mới',
              style: TextStyle(color: Colors.white70)),
        ),
      ],
    );
  }

  /// Widget hàng tuỳ chọn
  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required VoidCallback? onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? Colors.purpleAccent),
      title: Text(title,
          style: TextStyle(color: color ?? Colors.white, fontSize: 16)),
      trailing:
          const Icon(Icons.arrow_forward_ios, color: Colors.white38, size: 16),
      onTap: onTap,
    );
  }
}
