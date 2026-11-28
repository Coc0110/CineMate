// Khung bố cục Admin Web (Sidebar + Header + Content).
// Sẽ kết nối React Router & Ant Design / TailwindCSS ở Sprint 1.

export default function AdminLayout({ children }) {
  return (
    <div className="min-h-screen flex bg-slate-950 text-slate-100">
      <aside className="w-64 border-r border-slate-800 p-4">
        <h1 className="text-xl font-bold text-red-500">CineMate Admin</h1>
        <nav className="mt-6 space-y-2 text-sm">
          <div>Dashboard</div>
          <div>Quản lý Phim</div>
          <div>Quản lý Lịch chiếu</div>
          <div>Kiểm duyệt Đánh giá</div>
          <div>Quản lý Người dùng</div>
          <div>Log Chatbot AI</div>
        </nav>
      </aside>
      <main className="flex-1 p-6">{children}</main>
    </div>
  );
}
