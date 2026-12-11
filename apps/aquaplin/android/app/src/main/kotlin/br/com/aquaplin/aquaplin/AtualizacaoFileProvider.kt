package br.com.aquaplin.aquaplin

import androidx.core.content.FileProvider

/** Classe própria para não se misturar com o FileProvider de outros plugins. */
class AtualizacaoFileProvider : FileProvider()
