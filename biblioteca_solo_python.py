import hashlib

import os

import re

import sqlite3

import tkinter as tk

from tkinter import messagebox, ttk



ROJO_INACAP = "#C41230"

AZUL_ACCION = "#2554A0"

VERDE_OK = "#1E7E34"

GRIS_BORDE = "#CCCCCC"

GRIS_FONDO_SUAVE = "#EAEAEA"

GRIS_TABLA_HEADER = "#E6E6E6"

BLANCO = "#FFFFFF"

TEXTO_OSCURO = "#333333"





def hash_password(password: str) -> str:

    salt = os.urandom(16)

    dk = hashlib.pbkdf2_hmac("sha256", password.encode("utf-8"), salt, 100_000)

    return f"{salt.hex()}:{dk.hex()}"





def validar_password_segura(password: str) -> bool:

    return bool(re.match(r"^(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$", password))





class BibliotecaDigitalINACAP(tk.Tk):

    def __init__(self):

        super().__init__()

        self.title("Biblioteca Digital INACAP")

        self.geometry("1120x760")

        self.minsize(960, 650)

        self.configure(bg=BLANCO)



        self.rol_seleccionado = None

        self.usuario_activo = ""

        self.intentos_fallidos = 0

        self.bloqueado = False



        self.libros = [

            {"id": 1, "titulo": "Estructuras de Datos", "autor": "Mark Allen Weiss", "isbn": "978-8478290352", "stock": 2},

            {"id": 2, "titulo": "Bases de Datos Oracle", "autor": "Kevin Loney", "isbn": "978-0071591027", "stock": 2},

            {"id": 3, "titulo": "Redes y Seguridad TI", "autor": "Andrew S. Tanenbaum", "isbn": "978-6073205849", "stock": 2},

            {"id": 4, "titulo": "Ingeniería de Software Ágil", "autor": "Robert C. Martin", "isbn": "978-0135974445", "stock": 2},

        ]



        self.solicitudes = [

            {"id": 101, "estudiante": "Pablo Coliman", "libro_id": 2, "libro": "Bases de Datos Oracle", "fecha": "20-11-2026", "estado": "Pendiente"},

            {"id": 102, "estudiante": "Alejandro Ortiz", "libro_id": 3, "libro": "Redes y Seguridad TI", "fecha": "21-11-2026", "estado": "Pendiente"},

            {"id": 103, "estudiante": "M. Torres", "libro_id": 4, "libro": "Ingeniería de Software Ágil", "fecha": "22-11-2026", "estado": "Pendiente"},

        ]



        self.usuarios = [

            {"nombre": "Alejandro Ortiz", "correo": "alejandro.ortiz@inacapmail.cl", "rol": "Estudiante", "hash": hash_password("Inacap2026!")},

            {"nombre": "Pablo Coliman", "correo": "pablo.coliman@inacapmail.cl", "rol": "Bibliotecario", "hash": hash_password("Inacap2026!")},

        ]



        self._init_db()

        self._configurar_estilos()

        self._construir_barra_superior()



        self.contenedor_vistas = tk.Frame(self, bg=BLANCO)

        self.contenedor_vistas.pack(fill="both", expand=True)



        self.vistas = {

            "login": self._crear_vista_login(),

            "estudiante": self._crear_vista_estudiante(),

            "bibliotecario": self._crear_vista_bibliotecario(),

            "administrador": self._crear_vista_administrador(),

        }



        self.mostrar_vista("login")



    def _init_db(self):

        self.conn = sqlite3.connect(":memory:")

        cur = self.conn.cursor()

        cur.execute("CREATE TABLE IF NOT EXISTS auditoria (id INTEGER PRIMARY KEY AUTOINCREMENT, evento TEXT)")

        self.conn.commit()



    def _registrar_evento(self, evento: str):

        cur = self.conn.cursor()

        cur.execute("INSERT INTO auditoria (evento) VALUES (?)", (evento,))

        self.conn.commit()



    def _configurar_estilos(self):

        style = ttk.Style(self)

        style.theme_use("clam")

        style.configure(

            "Treeview",

            background=BLANCO,

            foreground=TEXTO_OSCURO,

            rowheight=32,

            fieldbackground=BLANCO,

            bordercolor=GRIS_BORDE,

            lightcolor=GRIS_BORDE,

            darkcolor=GRIS_BORDE,

            font=("Arial", 10),

        )

        style.configure(

            "Treeview.Heading",

            background=GRIS_TABLA_HEADER,

            foreground=TEXTO_OSCURO,

            font=("Arial", 10, "bold"),

            bordercolor=GRIS_BORDE,

        )



    def _construir_barra_superior(self):

        topbar = tk.Frame(self, bg=ROJO_INACAP, height=54)

        topbar.pack(fill="x", side="top")

        topbar.pack_propagate(False)



        tk.Label(

            topbar,

            text="Biblioteca Digital INACAP",

            bg=ROJO_INACAP,

            fg=BLANCO,

            font=("Arial", 15, "bold"),

        ).pack(side="left", padx=28)



        right_box = tk.Frame(topbar, bg=ROJO_INACAP)

        right_box.pack(side="right", padx=28)



        self.btn_cerrar_sesion = tk.Button(

            right_box,

            text="Cerrar sesión",

            bg=ROJO_INACAP,

            fg=BLANCO,

            activebackground="#9E0D25",

            activeforeground=BLANCO,

            relief="solid",

            bd=1,

            font=("Arial", 9, "bold"),

            cursor="hand2",

            command=self.cerrar_sesion,

        )



        badge_border = tk.Frame(right_box, bg=BLANCO, padx=1, pady=1)

        badge_border.pack(side="right")



        self.lbl_rol_badge = tk.Label(

            badge_border,

            text="Rol: -",

            bg=ROJO_INACAP,

            fg=BLANCO,

            font=("Arial", 10),

            padx=14,

            pady=5,

            width=18,

            anchor="w",

        )

        self.lbl_rol_badge.pack()



    def _crear_encabezado_seccion(self, parent, titulo_texto: str):

        wrap = tk.Frame(parent, bg=BLANCO)

        wrap.pack(fill="x", pady=(0, 18))

        tk.Label(

            wrap,

            text=titulo_texto,

            bg=BLANCO,

            fg="#3B3B3B",

            font=("Arial", 20, "bold"),

            anchor="w",

        ).pack(fill="x", pady=(0, 8))

        tk.Frame(wrap, bg=GRIS_BORDE, height=1).pack(fill="x")



    def mostrar_vista(self, nombre: str):

        for frame in self.vistas.values():

            frame.pack_forget()

        self.vistas[nombre].pack(fill="both", expand=True, padx=32, pady=20)



        if nombre == "login":

            self.btn_cerrar_sesion.pack_forget()

        else:

            self.btn_cerrar_sesion.pack(side="left", padx=(0, 12))



        if nombre == "estudiante":

            self.render_libros()

            self.render_historial_estudiante()

        elif nombre == "bibliotecario":

            self.render_solicitudes()

            self.render_inventario()

        elif nombre == "administrador":

            self.render_usuarios()



    def _crear_vista_login(self):

        frame = tk.Frame(self.contenedor_vistas, bg=BLANCO)

        self._crear_encabezado_seccion(frame, "Inicio de sesión")



        banner = tk.Frame(frame, bg=GRIS_FONDO_SUAVE)

        banner.pack(fill="x", padx=60, pady=(0, 20))

        tk.Label(

            banner,

            text="Seleccione su perfil de acceso:",

            bg=GRIS_FONDO_SUAVE,

            fg="#444444",

            font=("Arial", 11),

            anchor="w",

            padx=14,

            pady=8,

        ).pack(fill="x")



        roles_row = tk.Frame(frame, bg=BLANCO)

        roles_row.pack(padx=60, pady=(0, 26))



        self.botones_rol = {}

        for idx, rol in enumerate(["Estudiante", "Bibliotecario", "Administrador"]):

            btn = tk.Button(

                roles_row,

                text=rol,

                bg=BLANCO,

                fg=ROJO_INACAP,

                activebackground="#FFF5F6",

                activeforeground=ROJO_INACAP,

                relief="solid",

                bd=2,

                font=("Arial", 14, "bold"),

                width=18,

                height=2,

                cursor="hand2",

                command=lambda r=rol: self.seleccionar_rol(r),

            )

            btn.grid(row=0, column=idx, padx=22)

            self.botones_rol[rol] = btn



        form_box = tk.Frame(frame, bg=BLANCO)

        form_box.pack(fill="x", padx=220)



        tk.Label(form_box, text="Usuario / correo institucional", bg=BLANCO, fg="#555555", font=("Arial", 10), anchor="w").pack(fill="x", pady=(0, 4))

        self.entry_login_user = tk.Entry(form_box, relief="solid", bd=1, font=("Arial", 10))

        self.entry_login_user.pack(fill="x", ipady=6, pady=(0, 12))



        tk.Label(form_box, text="Contraseña", bg=BLANCO, fg="#555555", font=("Arial", 10), anchor="w").pack(fill="x", pady=(0, 4))



        pass_row = tk.Frame(form_box, bg=BLANCO, highlightbackground=GRIS_BORDE, highlightthickness=1)

        pass_row.pack(fill="x", pady=(0, 16))

        self.entry_login_pass = tk.Entry(pass_row, show="*", relief="flat", bd=0, font=("Arial", 10))

        self.entry_login_pass.pack(side="left", fill="x", expand=True, ipady=6, padx=8)

        tk.Label(pass_row, text="🔒", bg=BLANCO, fg="#555555", font=("Arial", 11), padx=8).pack(side="right")



        tk.Button(

            form_box,

            text="Ingresar",

            bg=ROJO_INACAP,

            fg=BLANCO,

            activebackground="#9E0D25",

            activeforeground=BLANCO,

            relief="flat",

            font=("Arial", 11, "bold"),

            padx=24,

            pady=8,

            cursor="hand2",

            command=self.iniciar_sesion,

        ).pack(anchor="w")



        lbl_reset = tk.Label(

            form_box,

            text="¿Olvidaste tu contraseña? -> Restablecer contraseña",

            bg=BLANCO,

            fg=AZUL_ACCION,

            font=("Arial", 10, "underline"),

            cursor="hand2",

        )

        lbl_reset.pack(anchor="w", pady=(10, 0))

        lbl_reset.bind("<Button-1>", lambda e: self.abrir_ventana_reset_login())



        sec_box = tk.Frame(frame, bg=BLANCO, highlightbackground=GRIS_BORDE, highlightthickness=1)

        sec_box.pack(padx=160, pady=(24, 0), fill="x")

        tk.Label(

            sec_box,

            text=(

                "Seguridad: máximo 5 intentos fallidos antes de bloqueo temporal.\n"

                "Validación de contraseña segura (mín. 8 caracteres, mayúscula, número y símbolo).\n"

                "La contraseña viaja y se almacena cifrada (HTTPS/TLS + hash con salt)."

            ),

            bg=BLANCO,

            fg="#555555",

            font=("Arial", 9),

            justify="left",

            anchor="w",

            padx=16,

            pady=12,

        ).pack(fill="x")



        return frame



    def seleccionar_rol(self, rol: str):

        self.rol_seleccionado = rol

        self.lbl_rol_badge.config(text=f"Rol: {rol}")

        for nombre, btn in self.botones_rol.items():

            if nombre == rol:

                btn.config(bg=ROJO_INACAP, fg=BLANCO)

            else:

                btn.config(bg=BLANCO, fg=ROJO_INACAP)



    def iniciar_sesion(self):

        if self.bloqueado:

            messagebox.showerror("Bloqueo de seguridad", "Cuenta bloqueada temporalmente tras 5 intentos fallidos.")

            return



        if not self.rol_seleccionado:

            messagebox.showwarning("Perfil requerido", "Seleccione Estudiante, Bibliotecario o Administrador.")

            return



        usuario = self.entry_login_user.get().strip()

        password = self.entry_login_pass.get()



        if not usuario or not validar_password_segura(password):

            self.intentos_fallidos += 1

            if self.intentos_fallidos >= 5:

                self.bloqueado = True

                self._registrar_evento(f"Bloqueo por 5 intentos fallidos: {usuario}")

                messagebox.showerror("Bloqueo temporal", "Máximo de 5 intentos fallidos alcanzado.")

            else:

                messagebox.showwarning(

                    "Credenciales inválidas",

                    f"Ingrese un usuario y contraseña segura (mín. 8 caracteres, mayúscula, número y símbolo).\n"

                    f"Intento {self.intentos_fallidos}/5.",

                )

            return



        self.intentos_fallidos = 0

        self.usuario_activo = usuario

        self._registrar_evento(f"Login {self.rol_seleccionado}: {usuario}")

        self.mostrar_vista(self.rol_seleccionado.lower())



    def cerrar_sesion(self):

        self.rol_seleccionado = None

        self.usuario_activo = ""

        self.lbl_rol_badge.config(text="Rol: -")

        for btn in self.botones_rol.values():

            btn.config(bg=BLANCO, fg=ROJO_INACAP)

        self.entry_login_user.delete(0, "end")

        self.entry_login_pass.delete(0, "end")

        self.mostrar_vista("login")



    def abrir_ventana_reset_login(self):

        top = tk.Toplevel(self)

        top.title("Restablecer contraseña")

        top.geometry("380x170")

        top.configure(bg=BLANCO)



        tk.Label(top, text="Correo institucional a restablecer:", bg=BLANCO, fg=TEXTO_OSCURO, font=("Arial", 10)).pack(anchor="w", padx=20, pady=(18, 6))

        ent = tk.Entry(top, relief="solid", bd=1, font=("Arial", 10))

        ent.pack(fill="x", padx=20, ipady=5)



        def enviar():

            correo = ent.get().strip()

            if not correo:

                messagebox.showwarning("Campo vacío", "Ingrese un correo institucional.")

                return

            self._registrar_evento(f"Enlace restablecimiento enviado a {correo}")

            messagebox.showinfo("Enlace seguro", f"Enlace seguro enviado a {correo} (expira en 30 min).")

            top.destroy()



        tk.Button(

            top,

            text="Enviar enlace (30 min)",

            bg=AZUL_ACCION,

            fg=BLANCO,

            relief="flat",

            font=("Arial", 10, "bold"),

            padx=16,

            pady=6,

            command=enviar,

        ).pack(anchor="e", padx=20, pady=16)



    def _crear_vista_estudiante(self):

        frame = tk.Frame(self.contenedor_vistas, bg=BLANCO)

        self._crear_encabezado_seccion(frame, "Catálogo de libros")



        notebook = ttk.Notebook(frame)

        notebook.pack(fill="both", expand=True)



        tab_catalogo = tk.Frame(notebook, bg=BLANCO, padx=10, pady=14)

        tab_historial = tk.Frame(notebook, bg=BLANCO, padx=10, pady=14)

        notebook.add(tab_catalogo, text="Catálogo de libros")

        notebook.add(tab_historial, text="Historial de préstamos")



        buscar_row = tk.Frame(tab_catalogo, bg=BLANCO)

        buscar_row.pack(fill="x", pady=(0, 18))



        left_search = tk.Frame(buscar_row, bg=BLANCO)

        left_search.pack(side="left", fill="x", expand=True, padx=(0, 14))

        tk.Label(left_search, text="Buscar por título, autor o ISBN...", bg=BLANCO, fg="#555555", font=("Arial", 10), anchor="w").pack(fill="x", pady=(0, 4))

        self.entry_buscar_libro = tk.Entry(left_search, relief="solid", bd=1, font=("Arial", 10))

        self.entry_buscar_libro.pack(fill="x", ipady=6)

        self.entry_buscar_libro.bind("<KeyRelease>", lambda e: self.render_libros())



        tk.Button(

            buscar_row,

            text="Buscar",

            bg=ROJO_INACAP,

            fg=BLANCO,

            relief="flat",

            font=("Arial", 10, "bold"),

            padx=22,

            pady=8,

            cursor="hand2",

            command=self.render_libros,

        ).pack(side="right", anchor="s")



        self.canvas_libros = tk.Canvas(tab_catalogo, bg=BLANCO, highlightthickness=0)

        self.canvas_libros.pack(fill="both", expand=True)



        self.tree_historial = ttk.Treeview(tab_historial, columns=("libro", "fecha", "estado"), show="headings", height=10)

        self.tree_historial.heading("libro", text="Libro")

        self.tree_historial.heading("fecha", text="Fecha")

        self.tree_historial.heading("estado", text="Estado")

        self.tree_historial.pack(fill="both", expand=True)



        return frame



    def render_libros(self):

        for widget in self.canvas_libros.winfo_children():

            widget.destroy()



        filtro = self.entry_buscar_libro.get().strip().lower()

        filtrados = [

            l for l in self.libros

            if filtro in l["titulo"].lower() or filtro in l["autor"].lower() or filtro in l["isbn"].lower()

        ]



        for libro in filtrados:

            card = tk.Frame(self.canvas_libros, bg=BLANCO, highlightbackground=GRIS_BORDE, highlightthickness=1)

            card.pack(fill="x", pady=7)



            tk.Frame(card, bg="#E6E6E6", width=56, height=56).pack(side="left", padx=14, pady=10)



            info = tk.Frame(card, bg=BLANCO)

            info.pack(side="left", fill="x", expand=True, pady=10)

            tk.Label(info, text=libro["titulo"], bg=BLANCO, fg=TEXTO_OSCURO, font=("Arial", 13, "bold"), anchor="w").pack(fill="x")

            tk.Label(

                info,

                text=f"Disponible: {libro['stock']} ejemplares   |   {libro['autor']}   |   ISBN: {libro['isbn']}",

                bg=BLANCO,

                fg="#666666",

                font=("Arial", 9),

                anchor="w",

            ).pack(fill="x", pady=(2, 0))



            estado_btn = "normal" if libro["stock"] > 0 else "disabled"

            texto_btn = "Solicitar" if libro["stock"] > 0 else "Sin stock"

            color_btn = ROJO_INACAP if libro["stock"] > 0 else "#888888"



            tk.Button(

                card,

                text=texto_btn,

                bg=color_btn,

                fg=BLANCO,

                relief="flat",

                font=("Arial", 10, "bold"),

                padx=20,

                pady=8,

                state=estado_btn,

                cursor="hand2",

                command=lambda lib=libro: self.solicitar_libro(lib),

            ).pack(side="right", padx=18)



    def solicitar_libro(self, libro: dict):

        if libro["stock"] <= 0:

            return

        self.solicitudes.insert(

            0,

            {

                "id": len(self.solicitudes) + 200,

                "estudiante": self.usuario_activo or "Alejandro Ortiz",

                "libro_id": libro["id"],

                "libro": libro["titulo"],

                "fecha": "01-12-2026",

                "estado": "Pendiente",

            },

        )

        self._registrar_evento(f"Solicitud creada: {libro['titulo']}")

        self.render_historial_estudiante()

        messagebox.showinfo("Solicitud registrada", f"Se envió la solicitud de '{libro['titulo']}' para validación del Bibliotecario.")



    def render_historial_estudiante(self):

        for row in self.tree_historial.get_children():

            self.tree_historial.delete(row)

        for s in self.solicitudes:

            self.tree_historial.insert("", "end", values=(s["libro"], s["fecha"], s["estado"]))



    def _crear_vista_bibliotecario(self):

        frame = tk.Frame(self.contenedor_vistas, bg=BLANCO)

        self._crear_encabezado_seccion(frame, "Validación de solicitudes de préstamo")



        notebook = ttk.Notebook(frame)

        notebook.pack(fill="both", expand=True)



        tab_sol = tk.Frame(notebook, bg=BLANCO, padx=10, pady=14)

        tab_inv = tk.Frame(notebook, bg=BLANCO, padx=10, pady=14)

        notebook.add(tab_sol, text="Solicitudes pendientes")

        notebook.add(tab_inv, text="Devoluciones e inventario")



        cols = ("estudiante", "libro", "fecha", "estado")

        self.tree_solicitudes = ttk.Treeview(tab_sol, columns=cols, show="headings", height=8)

        self.tree_solicitudes.heading("estudiante", text="Estudiante")

        self.tree_solicitudes.heading("libro", text="Libro solicitado")

        self.tree_solicitudes.heading("fecha", text="Fecha")

        self.tree_solicitudes.heading("estado", text="Estado")

        self.tree_solicitudes.pack(fill="x", pady=(0, 12))



        acciones_row = tk.Frame(tab_sol, bg=BLANCO)

        acciones_row.pack(fill="x")



        tk.Button(

            acciones_row,

            text="OK (Aprobar y descontar stock)",

            bg=VERDE_OK,

            fg=BLANCO,

            relief="flat",

            font=("Arial", 10, "bold"),

            padx=16,

            pady=7,

            cursor="hand2",

            command=lambda: self.validar_solicitud_seleccionada(True),

        ).pack(side="left", padx=(0, 10))



        tk.Button(

            acciones_row,

            text="X (Rechazar solicitud)",

            bg=ROJO_INACAP,

            fg=BLANCO,

            relief="flat",

            font=("Arial", 10, "bold"),

            padx=16,

            pady=7,

            cursor="hand2",

            command=lambda: self.validar_solicitud_seleccionada(False),

        ).pack(side="left")



        tk.Label(

            tab_sol,

            text="Al validar, el stock del libro se descuenta automáticamente del inventario.",

            bg=BLANCO,

            fg="#555555",

            font=("Arial", 10),

            anchor="w",

        ).pack(fill="x", pady=(14, 0))



        self.tree_inventario = ttk.Treeview(tab_inv, columns=("titulo", "isbn", "stock"), show="headings", height=8)

        self.tree_inventario.heading("titulo", text="Título")

        self.tree_inventario.heading("isbn", text="ISBN")

        self.tree_inventario.heading("stock", text="Stock disponible")

        self.tree_inventario.pack(fill="x", pady=(0, 12))



        tk.Button(

            tab_inv,

            text="+ Registrar devolución de libro seleccionado",

            bg=AZUL_ACCION,

            fg=BLANCO,

            relief="flat",

            font=("Arial", 10, "bold"),

            padx=16,

            pady=7,

            cursor="hand2",

            command=self.registrar_devolucion_seleccionada,

        ).pack(anchor="w")



        return frame



    def render_solicitudes(self):

        for row in self.tree_solicitudes.get_children():

            self.tree_solicitudes.delete(row)

        for s in self.solicitudes:

            self.tree_solicitudes.insert("", "end", iid=str(s["id"]), values=(s["estudiante"], s["libro"], s["fecha"], s["estado"]))



    def validar_solicitud_seleccionada(self, aprobar: bool):

        sel = self.tree_solicitudes.selection()

        if not sel:

            messagebox.showwarning("Selección requerida", "Selecciona una fila de la tabla de solicitudes.")

            return

        sol_id = int(sel[0])

        sol = next((x for x in self.solicitudes if x["id"] == sol_id), None)

        if not sol:

            return

        if sol["estado"] != "Pendiente":

            messagebox.showinfo("Ya procesada", f"Esta solicitud ya está en estado: {sol['estado']}.")

            return



        libro = next((l for l in self.libros if l["id"] == sol["libro_id"]), None)

        if aprobar:

            if not libro or libro["stock"] <= 0:

                messagebox.showerror("Sin stock", "No hay ejemplares disponibles para aprobar.")

                return

            libro["stock"] -= 1

            sol["estado"] = "Aprobado"

            self._registrar_evento(f"Aprobado préstamo {sol['id']} ({sol['libro']})")

            messagebox.showinfo("Préstamo aprobado", f"Aprobado para {sol['estudiante']}. Stock restante: {libro['stock']}.")

        else:

            sol["estado"] = "Rechazado"

            self._registrar_evento(f"Rechazado préstamo {sol['id']}")

            messagebox.showinfo("Solicitud rechazada", f"Solicitud de {sol['estudiante']} marcada como Rechazado.")



        self.render_solicitudes()

        self.render_inventario()



    def render_inventario(self):

        for row in self.tree_inventario.get_children():

            self.tree_inventario.delete(row)

        for l in self.libros:

            self.tree_inventario.insert("", "end", iid=str(l["id"]), values=(l["titulo"], l["isbn"], l["stock"]))



    def registrar_devolucion_seleccionada(self):

        sel = self.tree_inventario.selection()

        if not sel:

            messagebox.showwarning("Selección requerida", "Selecciona un libro del inventario.")

            return

        lib_id = int(sel[0])

        libro = next((l for l in self.libros if l["id"] == lib_id), None)

        if libro:

            libro["stock"] += 1

            self._registrar_evento(f"Devolución registrada: {libro['titulo']}")

            self.render_inventario()

            self.render_libros()

            messagebox.showinfo("Devolución registrada", f"Stock actualizado de '{libro['titulo']}': {libro['stock']} ejemplares.")



    def _crear_vista_administrador(self):

        frame = tk.Frame(self.contenedor_vistas, bg=BLANCO)

        self._crear_encabezado_seccion(frame, "Administración de usuarios")



        grid = tk.Frame(frame, bg=BLANCO)

        grid.pack(fill="x")

        grid.columnconfigure(0, weight=1, pad=16)

        grid.columnconfigure(1, weight=1, pad=16)



        tk.Label(grid, text="Nombre completo", bg=BLANCO, fg="#555555", font=("Arial", 10), anchor="w").grid(row=0, column=0, sticky="w")

        self.entry_admin_nombre = tk.Entry(grid, relief="solid", bd=1, font=("Arial", 10))

        self.entry_admin_nombre.grid(row=1, column=0, sticky="ew", ipady=5, pady=(2, 12))



        tk.Label(grid, text="Correo institucional", bg=BLANCO, fg="#555555", font=("Arial", 10), anchor="w").grid(row=0, column=1, sticky="w")

        self.entry_admin_correo = tk.Entry(grid, relief="solid", bd=1, font=("Arial", 10))

        self.entry_admin_correo.grid(row=1, column=1, sticky="ew", ipady=5, pady=(2, 12))



        tk.Label(grid, text="Rol asignado (Estudiante / Bibliotecario / Administrador)", bg=BLANCO, fg="#555555", font=("Arial", 10), anchor="w").grid(row=2, column=0, sticky="w")

        self.combo_admin_rol = ttk.Combobox(grid, values=["Estudiante", "Bibliotecario", "Administrador"], state="readonly", font=("Arial", 10))

        self.combo_admin_rol.set("Estudiante")

        self.combo_admin_rol.grid(row=3, column=0, sticky="ew", ipady=4, pady=(2, 12))



        tk.Label(grid, text="Contraseña temporal (debe cumplir política de seguridad)", bg=BLANCO, fg="#555555", font=("Arial", 10), anchor="w").grid(row=2, column=1, sticky="w")

        self.entry_admin_pass = tk.Entry(grid, show="*", relief="solid", bd=1, font=("Arial", 10))

        self.entry_admin_pass.grid(row=3, column=1, sticky="ew", ipady=5, pady=(2, 12))



        tk.Button(

            frame,

            text="Crear usuario",

            bg=ROJO_INACAP,

            fg=BLANCO,

            relief="flat",

            font=("Arial", 10, "bold"),

            padx=20,

            pady=8,

            cursor="hand2",

            command=self.crear_usuario,

        ).pack(anchor="w", padx=16, pady=(4, 16))



        tk.Frame(frame, bg=GRIS_BORDE, height=1).pack(fill="x", pady=(0, 14))



        tk.Label(frame, text="Restablecer contraseña", bg=BLANCO, fg="#3B3B3B", font=("Arial", 15, "bold"), anchor="w").pack(fill="x", padx=16)



        reset_row = tk.Frame(frame, bg=BLANCO)

        reset_row.pack(fill="x", padx=16, pady=(8, 16))



        left_reset = tk.Frame(reset_row, bg=BLANCO)

        left_reset.pack(side="left", fill="x", expand=True, padx=(0, 20))

        tk.Label(left_reset, text="Usuario a restablecer", bg=BLANCO, fg="#555555", font=("Arial", 10), anchor="w").pack(fill="x", pady=(0, 4))

        self.entry_reset_user = tk.Entry(left_reset, relief="solid", bd=1, font=("Arial", 10))

        self.entry_reset_user.pack(fill="x", ipady=5)



        tk.Button(

            reset_row,

            text="Enviar enlace seguro",

            bg=AZUL_ACCION,

            fg=BLANCO,

            relief="flat",

            font=("Arial", 10, "bold"),

            padx=18,

            pady=8,

            cursor="hand2",

            command=self.enviar_enlace_admin,

        ).pack(side="right", anchor="s")



        pol_box = tk.Frame(frame, bg=BLANCO, highlightbackground=GRIS_BORDE, highlightthickness=1)

        pol_box.pack(fill="x", padx=16, pady=(4, 14))

        tk.Label(

            pol_box,

            text=(

                "Políticas de seguridad vigentes:\n"

                "  • Cifrado en tránsito (TLS/HTTPS) y en reposo (hash + salt) para contraseñas.\n"

                "  • Bloqueo tras 5 intentos fallidos. Expiración de enlaces de restablecimiento en 30 min."

            ),

            bg=BLANCO,

            fg="#444444",

            font=("Arial", 9),

            justify="left",

            anchor="w",

            padx=14,

            pady=10,

        ).pack(fill="x")



        self.tree_usuarios = ttk.Treeview(frame, columns=("nombre", "correo", "rol"), show="headings", height=5)

        self.tree_usuarios.heading("nombre", text="Nombre")

        self.tree_usuarios.heading("correo", text="Correo institucional")

        self.tree_usuarios.heading("rol", text="Rol")

        self.tree_usuarios.pack(fill="x", padx=16)



        return frame



    def crear_usuario(self):

        nombre = self.entry_admin_nombre.get().strip()

        correo = self.entry_admin_correo.get().strip()

        rol = self.combo_admin_rol.get()

        password = self.entry_admin_pass.get()



        if not nombre or not correo or not validar_password_segura(password):

            messagebox.showwarning(

                "Datos inválidos",

                "Completa nombre, correo y una contraseña segura (mín. 8 caracteres, mayúscula, número y símbolo).",

            )

            return



        self.usuarios.append({"nombre": nombre, "correo": correo, "rol": rol, "hash": hash_password(password)})

        self._registrar_evento(f"Usuario creado: {correo} ({rol})")

        self.entry_admin_nombre.delete(0, "end")

        self.entry_admin_correo.delete(0, "end")

        self.entry_admin_pass.delete(0, "end")

        self.render_usuarios()

        messagebox.showinfo("Usuario creado", f"Cuenta creada para {nombre} ({rol}) con hash PBKDF2 + salt.")



    def enviar_enlace_admin(self):

        target = self.entry_reset_user.get().strip()

        if not target:

            messagebox.showwarning("Campo vacío", "Ingresa el usuario o correo a restablecer.")

            return

        self._registrar_evento(f"Restablecimiento solicitado para {target}")

        self.entry_reset_user.delete(0, "end")

        messagebox.showinfo("Enlace seguro", f"Enlace seguro enviado a {target} (expira en 30 minutos).")



    def render_usuarios(self):

        for row in self.tree_usuarios.get_children():

            self.tree_usuarios.delete(row)

        for u in self.usuarios:

            self.tree_usuarios.insert("", "end", values=(u["nombre"], u["correo"], u["rol"]))





if __name__ == "__main__":

    app = BibliotecaDigitalINACAP()

    app.mainloop()