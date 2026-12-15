using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Windows.Forms;

namespace TurAcentesi
{
    public static class DbHelper
    {
        public static readonly string ConnectionString =
            ConfigurationManager.ConnectionStrings["TurAcentesiDBConnectionString"].ConnectionString;

        public static DataTable GetTable(string spName, params SqlParameter[] parameters)
        {
            using (SqlConnection connection = new SqlConnection(ConnectionString))
            using (SqlCommand cmd = new SqlCommand(spName, connection))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddRange(parameters);
                DataTable dt = new DataTable();
                new SqlDataAdapter(cmd).Fill(dt);
                return dt;
            }
        }

        public static void Exec(string spName, params SqlParameter[] parameters)
        {
            using (SqlConnection connection = new SqlConnection(ConnectionString))
            using (SqlCommand cmd = new SqlCommand(spName, connection))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddRange(parameters);
                connection.Open();
                cmd.ExecuteNonQuery();
            }
        }

        // Artık ham SELECT query yok, doğrudan Stored Procedure çağırır
        public static void FillCombo(ComboBox cb, string spName, string idCol, string nameCol, bool addAllRow)
        {
            DataTable dt = GetTable(spName);

            if (addAllRow)
            {
                DataRow all = dt.NewRow();
                all[idCol] = 0;
                all[nameCol] = "Tümü";
                dt.Rows.InsertAt(all, 0);
            }

            cb.DataSource = dt;
            cb.DisplayMember = nameCol;
            cb.ValueMember = idCol;
        }

        public static object ComboIdOrNull(ComboBox cb)
        {
            if (cb.SelectedValue == null) return DBNull.Value;
            int id = Convert.ToInt32(cb.SelectedValue);
            return id == 0 ? (object)DBNull.Value : id;
        }

        public static object DecimalOrNull(string text)
        {
            decimal value;
            return decimal.TryParse(text, out value) ? (object)value : DBNull.Value;
        }

        public static object TextOrNull(string text)
        {
            return string.IsNullOrWhiteSpace(text) ? (object)DBNull.Value : text.Trim();
        }

        public static string CleanPhone(string masked)
        {
            string tel = masked.Replace("(", "").Replace(")", "").Replace("_", "").Replace(" ", "");
            return tel.StartsWith("0") ? tel : "0" + tel;
        }

        public static void FormatGrid(DataGridView grid)
        {
            foreach (string col in new[] { "tour_id", "region_id", "transport_id", "type_id", "is_active" })
                if (grid.Columns.Contains(col)) grid.Columns[col].Visible = false;

            var basliklar = new Dictionary<string, string>
            {
                { "tour_name",         "Tur Adı" },
                { "region_name",       "Bölge" },
                { "transport_name",    "Ulaşım" },
                { "type_name",         "Tur Türü" },
                { "price",             "Fiyat" },
                { "duration_days",     "Süre (Gün)" },
                { "start_date",        "Başlangıç Tarihi" },
                { "quota",             "Kontenjan" },
                { "tour_description",  "Açıklama" },
                { "reservation_id",    "Rez. No" },
                { "customer_name",     "Müşteri Adı" },
                { "customer_surname",  "Soyadı" },
                { "customer_tel",      "Telefon" },
                { "customer_mail",     "E-Posta" },
                { "person_count",      "Kişi Sayısı" },
                { "total_price",       "Toplam Tutar" },
                { "reservation_date",  "Rezervasyon Tarihi" },
                { "reservation_count", "Rezervasyon Sayısı" },
                { "total_persons",     "Toplam Kişi" },
                { "total_revenue",     "Toplam Ciro" },
                { "total_spent",       "Toplam Harcama" }
            };

            foreach (var item in basliklar)
                if (grid.Columns.Contains(item.Key))
                    grid.Columns[item.Key].HeaderText = item.Value;

            foreach (string col in new[] { "price", "total_price", "total_revenue", "total_spent" })
            {
                if (grid.Columns.Contains(col))
                {
                    grid.Columns[col].DefaultCellStyle.Format = "#,##0.00 ₺";
                    grid.Columns[col].DefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleRight;
                }
            }

            if (grid.Columns.Contains("start_date"))
                grid.Columns["start_date"].DefaultCellStyle.Format = "dd.MM.yyyy";
            if (grid.Columns.Contains("reservation_date"))
                grid.Columns["reservation_date"].DefaultCellStyle.Format = "dd.MM.yyyy HH:mm";
        }
    }

    /* ======================================================
       ANA EKRAN: MÜŞTERİ / TURLAR (Form1)
       ====================================================== */
    public partial class Form1 : Form
    {
        ComboBox combo_region, combo_transport, combo_type;
        TextBox txt_min_price, txt_max_price, txt_search, txt_name, txt_surname, txt_mail;
        MaskedTextBox masked_tel;
        NumericUpDown num_person;
        CheckBox chk_available;
        DataGridView dataGridView1;

        public Form1()
        {
            InitializeComponent();
            ArayuzuOlustur();
            this.Load += Form1_Load;
        }

        private void ArayuzuOlustur()
        {
            this.Text = "Tur Acentesi - Müşteri Ekranı";
            this.Size = new Size(1050, 680);
            this.StartPosition = FormStartPosition.CenterScreen;

            GroupBox grpFilter = new GroupBox { Text = "Tur Filtrele", Location = new Point(15, 10), Size = new Size(1000, 110) };

            grpFilter.Controls.Add(new Label { Text = "Bölge:", Location = new Point(15, 25), AutoSize = true });
            combo_region = new ComboBox { Location = new Point(65, 22), Width = 130, DropDownStyle = ComboBoxStyle.DropDownList };

            grpFilter.Controls.Add(new Label { Text = "Ulaşım:", Location = new Point(210, 25), AutoSize = true });
            combo_transport = new ComboBox { Location = new Point(265, 22), Width = 110, DropDownStyle = ComboBoxStyle.DropDownList };

            grpFilter.Controls.Add(new Label { Text = "Tür:", Location = new Point(390, 25), AutoSize = true });
            combo_type = new ComboBox { Location = new Point(425, 22), Width = 110, DropDownStyle = ComboBoxStyle.DropDownList };

            grpFilter.Controls.Add(new Label { Text = "Min Fiyat:", Location = new Point(550, 25), AutoSize = true });
            txt_min_price = new TextBox { Location = new Point(615, 22), Width = 75 };

            grpFilter.Controls.Add(new Label { Text = "Max Fiyat:", Location = new Point(705, 25), AutoSize = true });
            txt_max_price = new TextBox { Location = new Point(770, 22), Width = 75 };

            Button btn_admin = new Button { Text = "Admin Girişi", Location = new Point(875, 20), Size = new Size(110, 28), BackColor = Color.LightSteelBlue };
            btn_admin.Click += (s, e) => { new Form_Admin_Login().ShowDialog(); ListAll(); };

            grpFilter.Controls.Add(new Label { Text = "Tur Ara:", Location = new Point(15, 65), AutoSize = true });
            txt_search = new TextBox { Location = new Point(65, 62), Width = 200 };

            chk_available = new CheckBox { Text = "Sadece Kontenjanı Olanlar", Location = new Point(285, 64), AutoSize = true };

            Button btn_filter = new Button { Text = "Filtrele", Location = new Point(470, 60), Size = new Size(90, 28) };
            btn_filter.Click += btn_filter_Click;

            Button btn_clear = new Button { Text = "Temizle", Location = new Point(570, 60), Size = new Size(90, 28) };
            btn_clear.Click += btn_clear_Click;

            grpFilter.Controls.AddRange(new Control[] { combo_region, combo_transport, combo_type, txt_min_price, txt_max_price, btn_admin, txt_search, chk_available, btn_filter, btn_clear });

            dataGridView1 = new DataGridView
            {
                Location = new Point(15, 130),
                Size = new Size(1000, 340),
                SelectionMode = DataGridViewSelectionMode.FullRowSelect,
                MultiSelect = false,
                ReadOnly = true,
                AllowUserToAddRows = false,
                AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill
            };

            GroupBox grpRes = new GroupBox { Text = "Seçili Tura Rezervasyon Yap", Location = new Point(15, 480), Size = new Size(1000, 140) };

            grpRes.Controls.Add(new Label { Text = "Ad:", Location = new Point(15, 35), AutoSize = true });
            txt_name = new TextBox { Location = new Point(75, 32), Width = 150 };

            grpRes.Controls.Add(new Label { Text = "Soyad:", Location = new Point(245, 35), AutoSize = true });
            txt_surname = new TextBox { Location = new Point(300, 32), Width = 150 };

            grpRes.Controls.Add(new Label { Text = "Telefon:", Location = new Point(470, 35), AutoSize = true });
            masked_tel = new MaskedTextBox { Location = new Point(530, 32), Width = 140, Mask = "(999) 999 99 99" };

            grpRes.Controls.Add(new Label { Text = "E-Posta:", Location = new Point(15, 80), AutoSize = true });
            txt_mail = new TextBox { Location = new Point(75, 77), Width = 220 };

            grpRes.Controls.Add(new Label { Text = "Kişi Sayısı:", Location = new Point(315, 80), AutoSize = true });
            num_person = new NumericUpDown { Location = new Point(390, 77), Width = 70, Minimum = 1, Maximum = 50, Value = 1 };

            Button btn_reserve = new Button { Text = "Rezervasyon Yap", Location = new Point(530, 72), Size = new Size(180, 35), BackColor = Color.LightGreen };
            btn_reserve.Click += btn_reserve_Click;

            grpRes.Controls.AddRange(new Control[] { txt_name, txt_surname, masked_tel, txt_mail, num_person, btn_reserve });

            this.Controls.AddRange(new Control[] { grpFilter, dataGridView1, grpRes });
        }

        private void Form1_Load(object sender, EventArgs e)
        {
            try
            {
                DbHelper.FillCombo(combo_region, "sp_select_Table_Regions", "region_id", "region_name", true);
                DbHelper.FillCombo(combo_transport, "sp_select_Table_Transport", "transport_id", "transport_name", true);
                DbHelper.FillCombo(combo_type, "sp_select_Table_TourType", "type_id", "type_name", true);
                ListAll();
            }
            catch (Exception ex) { MessageBox.Show("Bağlantı/Yükleme hatası: " + ex.Message); }
        }

        private void ListAll()
        {
            dataGridView1.DataSource = DbHelper.GetTable("sp_new_select_Table_Tours");
            DbHelper.FormatGrid(dataGridView1);
        }

        private void btn_filter_Click(object sender, EventArgs e)
        {
            try
            {
                dataGridView1.DataSource = DbHelper.GetTable("sp_new_filter_Table_Tours",
                    new SqlParameter("@region_id", DbHelper.ComboIdOrNull(combo_region)),
                    new SqlParameter("@transport_id", DbHelper.ComboIdOrNull(combo_transport)),
                    new SqlParameter("@type_id", DbHelper.ComboIdOrNull(combo_type)),
                    new SqlParameter("@min_price", DbHelper.DecimalOrNull(txt_min_price.Text)),
                    new SqlParameter("@max_price", DbHelper.DecimalOrNull(txt_max_price.Text)),
                    new SqlParameter("@search", DbHelper.TextOrNull(txt_search.Text)),
                    new SqlParameter("@only_available", chk_available.Checked));

                DbHelper.FormatGrid(dataGridView1);
                if (dataGridView1.Rows.Count == 0) MessageBox.Show("Bu kriterlere uygun tur bulunamadı.");
            }
            catch (Exception ex) { MessageBox.Show("Filtreleme hatası: " + ex.Message); }
        }

        private void btn_clear_Click(object sender, EventArgs e)
        {
            combo_region.SelectedIndex = 0; combo_transport.SelectedIndex = 0; combo_type.SelectedIndex = 0;
            txt_min_price.Clear(); txt_max_price.Clear(); txt_search.Clear(); chk_available.Checked = false;
            ListAll();
        }

        private void btn_reserve_Click(object sender, EventArgs e)
        {
            if (dataGridView1.SelectedRows.Count == 0) { MessageBox.Show("Lütfen bir tur seçiniz."); return; }
            if (string.IsNullOrWhiteSpace(txt_name.Text) || string.IsNullOrWhiteSpace(txt_surname.Text) ||
                string.IsNullOrWhiteSpace(txt_mail.Text) || !masked_tel.MaskCompleted)
            {
                MessageBox.Show("Lütfen ad, soyad, telefon ve e-posta bilgilerini eksiksiz giriniz.");
                return;
            }

            try
            {
                int tourId = Convert.ToInt32(dataGridView1.SelectedRows[0].Cells["tour_id"].Value);
                DbHelper.Exec("sp_new_insert_Table_Reservation",
                    new SqlParameter("@tour_id", tourId),
                    new SqlParameter("@customer_name", txt_name.Text.Trim()),
                    new SqlParameter("@customer_surname", txt_surname.Text.Trim()),
                    new SqlParameter("@customer_tel", DbHelper.CleanPhone(masked_tel.Text)),
                    new SqlParameter("@customer_mail", txt_mail.Text.Trim()),
                    new SqlParameter("@person_count", (int)num_person.Value));

                MessageBox.Show("Rezervasyonunuz başarıyla oluşturuldu!", "Başarılı", MessageBoxButtons.OK, MessageBoxIcon.Information);
                txt_name.Clear(); txt_surname.Clear(); txt_mail.Clear(); masked_tel.Clear(); num_person.Value = 1;
                btn_filter_Click(sender, e);
            }
            catch (SqlException ex) { MessageBox.Show(ex.Message, "Rezervasyon yapılamadı"); }
            catch (Exception ex) { MessageBox.Show("Hata: " + ex.Message); }
        }
    }

    /* ======================================================
       ADMİN GİRİŞ EKRANI
       ====================================================== */
    public class Form_Admin_Login : Form
    {
        TextBox txt_username, txt_password;

        public Form_Admin_Login()
        {
            this.Text = "Admin Girişi";
            this.Size = new Size(320, 190);
            this.StartPosition = FormStartPosition.CenterParent;
            this.FormBorderStyle = FormBorderStyle.FixedDialog;
            this.MaximizeBox = false;

            this.Controls.Add(new Label { Text = "Kullanıcı Adı:", Location = new Point(20, 25), AutoSize = true });
            txt_username = new TextBox { Location = new Point(115, 22), Width = 160 };

            this.Controls.Add(new Label { Text = "Şifre:", Location = new Point(20, 60), AutoSize = true });
            txt_password = new TextBox { Location = new Point(115, 57), Width = 160, UseSystemPasswordChar = true };

            Button btn_login = new Button { Text = "Giriş Yap", Location = new Point(115, 95), Size = new Size(160, 32) };
            btn_login.Click += btn_login_Click;

            this.Controls.AddRange(new Control[] { txt_username, txt_password, btn_login });
        }

        private void btn_login_Click(object sender, EventArgs e)
        {
            try
            {
                using (SqlConnection connection = new SqlConnection(DbHelper.ConnectionString))
                using (SqlCommand cmd = new SqlCommand("sp_new_login_Admin", connection))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@username", txt_username.Text.Trim());
                    cmd.Parameters.AddWithValue("@password", txt_password.Text);
                    connection.Open();

                    if (Convert.ToInt32(cmd.ExecuteScalar()) == 1)
                    {
                        this.Hide();
                        new Form_Admin().ShowDialog();
                        this.Close();
                    }
                    else MessageBox.Show("Kullanıcı adı veya şifre hatalı.");
                }
            }
            catch (Exception ex) { MessageBox.Show("Giriş hatası: " + ex.Message); }
        }
    }

    /* ======================================================
       ADMİN YÖNETİM PANELİ + ÖZEL RAPORLAR
       ====================================================== */
    public class Form_Admin : Form
    {
        private int editingTourId = 0;
        TextBox txt_tour_name, txt_price, txt_description;
        ComboBox combo_region, combo_transport, combo_type;
        NumericUpDown num_days, num_quota;
        DateTimePicker dtp_start;
        DataGridView dataGridView1;

        public Form_Admin()
        {
            this.Text = "Tur Acentesi - Admin Paneli";
            this.Size = new Size(1050, 710);
            this.StartPosition = FormStartPosition.CenterScreen;

            GroupBox grp = new GroupBox { Text = "Tur Bilgileri", Location = new Point(15, 10), Size = new Size(1000, 155) };

            grp.Controls.Add(new Label { Text = "Tur Adı:", Location = new Point(15, 28), AutoSize = true });
            txt_tour_name = new TextBox { Location = new Point(85, 25), Width = 220 };

            grp.Controls.Add(new Label { Text = "Bölge:", Location = new Point(325, 28), AutoSize = true });
            combo_region = new ComboBox { Location = new Point(375, 25), Width = 140, DropDownStyle = ComboBoxStyle.DropDownList };

            grp.Controls.Add(new Label { Text = "Ulaşım:", Location = new Point(535, 28), AutoSize = true });
            combo_transport = new ComboBox { Location = new Point(590, 25), Width = 130, DropDownStyle = ComboBoxStyle.DropDownList };

            grp.Controls.Add(new Label { Text = "Tür:", Location = new Point(740, 28), AutoSize = true });
            combo_type = new ComboBox { Location = new Point(780, 25), Width = 130, DropDownStyle = ComboBoxStyle.DropDownList };

            grp.Controls.Add(new Label { Text = "Fiyat:", Location = new Point(15, 68), AutoSize = true });
            txt_price = new TextBox { Location = new Point(85, 65), Width = 100 };

            grp.Controls.Add(new Label { Text = "Gün:", Location = new Point(205, 68), AutoSize = true });
            num_days = new NumericUpDown { Location = new Point(245, 65), Width = 60, Minimum = 1, Maximum = 60, Value = 1 };

            grp.Controls.Add(new Label { Text = "Kontenjan:", Location = new Point(325, 68), AutoSize = true });
            num_quota = new NumericUpDown { Location = new Point(395, 65), Width = 70, Minimum = 0, Maximum = 500, Value = 20 };

            grp.Controls.Add(new Label { Text = "Başlangıç:", Location = new Point(485, 68), AutoSize = true });
            dtp_start = new DateTimePicker { Location = new Point(555, 65), Width = 165, Format = DateTimePickerFormat.Short };

            grp.Controls.Add(new Label { Text = "Açıklama:", Location = new Point(15, 108), AutoSize = true });
            txt_description = new TextBox { Location = new Point(85, 105), Width = 825 };

            grp.Controls.AddRange(new Control[] { txt_tour_name, combo_region, combo_transport, combo_type, txt_price, num_days, num_quota, dtp_start, txt_description });

            // --- CRUD BUTONLARI ---
            Button btn_save = new Button { Text = "Kaydet", Location = new Point(15, 175), Size = new Size(95, 32) };
            btn_save.Click += btn_save_Click;

            Button btn_select = new Button { Text = "Turları Listele", Location = new Point(118, 175), Size = new Size(105, 32) };
            btn_select.Click += btn_select_Click;

            Button btn_start_upd = new Button { Text = "Güncelleme Başlat", Location = new Point(231, 175), Size = new Size(130, 32) };
            btn_start_upd.Click += btn_starting_update_Click;

            Button btn_update = new Button { Text = "Güncelle", Location = new Point(369, 175), Size = new Size(95, 32) };
            btn_update.Click += btn_update_Click;

            Button btn_delete = new Button { Text = "Sil", Location = new Point(472, 175), Size = new Size(80, 32), BackColor = Color.MistyRose };
            btn_delete.Click += btn_delete_Click;

            // --- ÖZEL SORGULAR & REZERVASYON BUTONLARI ---
            Button btn_res = new Button { Text = "Rezervasyonlar", Location = new Point(575, 175), Size = new Size(110, 32), BackColor = Color.LightYellow };
            btn_res.Click += (s, e) => RaporGetir("sp_new_select_Table_Reservation");

            Button btn_rep_region = new Button { Text = "Bölge Cirosu", Location = new Point(693, 175), Size = new Size(100, 32), BackColor = Color.AliceBlue };
            btn_rep_region.Click += (s, e) => RaporGetir("sp_report_Region_Stats");

            Button btn_rep_cust = new Button { Text = "En İyi Müşteri", Location = new Point(801, 175), Size = new Size(105, 32), BackColor = Color.AliceBlue };
            btn_rep_cust.Click += (s, e) => RaporGetir("sp_report_Top_Customer");

            Button btn_rep_exp = new Button { Text = "En Pahalılar", Location = new Point(914, 175), Size = new Size(100, 32), BackColor = Color.AliceBlue };
            btn_rep_exp.Click += (s, e) => RaporGetir("sp_report_MostExpensive_Tour");

            dataGridView1 = new DataGridView
            {
                Location = new Point(15, 220),
                Size = new Size(1000, 430),
                SelectionMode = DataGridViewSelectionMode.FullRowSelect,
                MultiSelect = false,
                ReadOnly = true,
                AllowUserToAddRows = false,
                AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill
            };

            this.Controls.AddRange(new Control[] { grp, btn_save, btn_select, btn_start_upd, btn_update, btn_delete, btn_res, btn_rep_region, btn_rep_cust, btn_rep_exp, dataGridView1 });
            this.Load += Form_Admin_Load;
        }

        private void RaporGetir(string spName)
        {
            try
            {
                dataGridView1.DataSource = DbHelper.GetTable(spName);
                DbHelper.FormatGrid(dataGridView1);
            }
            catch (Exception ex) { MessageBox.Show("Rapor hatası: " + ex.Message); }
        }

        private void Form_Admin_Load(object sender, EventArgs e)
        {
            try
            {
                DbHelper.FillCombo(combo_region, "sp_select_Table_Regions", "region_id", "region_name", false);
                DbHelper.FillCombo(combo_transport, "sp_select_Table_Transport", "transport_id", "transport_name", false);
                DbHelper.FillCombo(combo_type, "sp_select_Table_TourType", "type_id", "type_name", false);
                ClearInputs();
                btn_select_Click(sender, e);
            }
            catch (Exception ex) { MessageBox.Show("Yükleme hatası: " + ex.Message); }
        }

        private void ClearInputs()
        {
            txt_tour_name.Clear(); txt_price.Clear(); txt_description.Clear();
            num_days.Value = 1; num_quota.Value = 0; dtp_start.Value = DateTime.Today;
            combo_region.SelectedIndex = -1; combo_transport.SelectedIndex = -1; combo_type.SelectedIndex = -1;
            editingTourId = 0;
        }

        private bool ReadAndValidate(out decimal price)
        {
            price = 0;
            if (string.IsNullOrWhiteSpace(txt_tour_name.Text) || combo_region.SelectedIndex < 0 ||
                combo_transport.SelectedIndex < 0 || combo_type.SelectedIndex < 0 ||
                !decimal.TryParse(txt_price.Text, out price) || price < 0)
            {
                MessageBox.Show("Lütfen tüm alanları doğru şekilde doldurunuz.");
                return false;
            }
            return true;
        }

        private void btn_save_Click(object sender, EventArgs e)
        {
            decimal price;
            if (!ReadAndValidate(out price)) return;
            try
            {
                DbHelper.Exec("sp_new_insert_Table_Tours",
                    new SqlParameter("@tour_name", txt_tour_name.Text.Trim()),
                    new SqlParameter("@region_id", Convert.ToInt32(combo_region.SelectedValue)),
                    new SqlParameter("@transport_id", Convert.ToInt32(combo_transport.SelectedValue)),
                    new SqlParameter("@type_id", Convert.ToInt32(combo_type.SelectedValue)),
                    new SqlParameter("@price", price),
                    new SqlParameter("@duration_days", (int)num_days.Value),
                    new SqlParameter("@start_date", dtp_start.Value.Date),
                    new SqlParameter("@quota", (int)num_quota.Value),
                    new SqlParameter("@tour_description", txt_description.Text.Trim()));

                MessageBox.Show("Tur başarıyla eklendi!");
                ClearInputs(); btn_select_Click(sender, e);
            }
            catch (Exception ex) { MessageBox.Show("Kayıt hatası: " + ex.Message); }
        }

        private void btn_select_Click(object sender, EventArgs e)
        {
            RaporGetir("sp_new_select_Table_Tours");
        }

        private void btn_starting_update_Click(object sender, EventArgs e)
        {
            if (dataGridView1.SelectedRows.Count == 0 || !dataGridView1.Columns.Contains("tour_id"))
            {
                MessageBox.Show("Lütfen önce Turları Listele deyip bir tur seçiniz.");
                return;
            }
            try
            {
                DataGridViewRow row = dataGridView1.SelectedRows[0];
                editingTourId = Convert.ToInt32(row.Cells["tour_id"].Value);
                txt_tour_name.Text = row.Cells["tour_name"].Value.ToString();
                txt_price.Text = row.Cells["price"].Value.ToString();
                txt_description.Text = row.Cells["tour_description"].Value.ToString();
                num_days.Value = Convert.ToInt32(row.Cells["duration_days"].Value);
                num_quota.Value = Convert.ToInt32(row.Cells["quota"].Value);
                dtp_start.Value = Convert.ToDateTime(row.Cells["start_date"].Value);
                combo_region.SelectedValue = Convert.ToInt32(row.Cells["region_id"].Value);
                combo_transport.SelectedValue = Convert.ToInt32(row.Cells["transport_id"].Value);
                combo_type.SelectedValue = Convert.ToInt32(row.Cells["type_id"].Value);
            }
            catch (Exception ex) { MessageBox.Show("Aktarma hatası: " + ex.Message); }
        }

        private void btn_update_Click(object sender, EventArgs e)
        {
            if (editingTourId == 0) { MessageBox.Show("Önce listeden bir tur seçip GÜNCELLEME BAŞLAT'a tıklayınız."); return; }
            decimal price;
            if (!ReadAndValidate(out price)) return;
            try
            {
                DbHelper.Exec("sp_new_update_Table_Tours",
                    new SqlParameter("@tour_id", editingTourId),
                    new SqlParameter("@tour_name", txt_tour_name.Text.Trim()),
                    new SqlParameter("@region_id", Convert.ToInt32(combo_region.SelectedValue)),
                    new SqlParameter("@transport_id", Convert.ToInt32(combo_transport.SelectedValue)),
                    new SqlParameter("@type_id", Convert.ToInt32(combo_type.SelectedValue)),
                    new SqlParameter("@price", price),
                    new SqlParameter("@duration_days", (int)num_days.Value),
                    new SqlParameter("@start_date", dtp_start.Value.Date),
                    new SqlParameter("@quota", (int)num_quota.Value),
                    new SqlParameter("@tour_description", txt_description.Text.Trim()));

                MessageBox.Show("Tur başarıyla güncellendi.");
                ClearInputs(); btn_select_Click(sender, e);
            }
            catch (Exception ex) { MessageBox.Show("Güncelleme hatası: " + ex.Message); }
        }

        private void btn_delete_Click(object sender, EventArgs e)
        {
            if (dataGridView1.SelectedRows.Count == 0 || !dataGridView1.Columns.Contains("tour_id"))
            {
                MessageBox.Show("Lütfen silmek için tur listesinden bir tur seçiniz.");
                return;
            }
            if (MessageBox.Show("Bu turu silmek istediğinize emin misiniz?", "Silme Onayı", MessageBoxButtons.YesNo, MessageBoxIcon.Warning) != DialogResult.Yes) return;
            try
            {
                int tourId = Convert.ToInt32(dataGridView1.SelectedRows[0].Cells["tour_id"].Value);
                DbHelper.Exec("sp_new_delete_Table_Tours", new SqlParameter("@tour_id", tourId));
                MessageBox.Show("Tur silindi!");
                btn_select_Click(sender, e);
            }
            catch (Exception ex) { MessageBox.Show("Silme hatası: " + ex.Message); }p
        }
    }
}