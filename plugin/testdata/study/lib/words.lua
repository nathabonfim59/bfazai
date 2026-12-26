local M = {}
M.en = {
  title = "Study", front = "What does it mean?", flip = "Flip", knew = "I knew it", missed = "I missed it",
  stop = "Stop studying", again = "Keep studying", hint = "Say “flip”, “I knew it”, “I missed it” or “stop studying”",
  keys = "space: flip   →: knew   ←: missed", count = "%d of %d", summary = "Summary", s_knew = "Knew at once",
  s_missed = "Missed", s_done = "Cards done", practise = "Practise these", none_due = "Nothing is due in %s. %s",
  next_due = "The next card comes back %s.", empty = "%s has no cards. Write one per line: front = back.",
  problems = "%d lines skipped: %s", left = "%d more are due.", result = "%d of %d done, %d missed.",
  closed = "Stopped. Your progress is saved.", nodeck = "I can't find %s.", which = "Which deck? Say “study the cards in” and a folder.",
  denied = "I can't read that folder without your permission.", in_min = "in %d min", in_h = "in %d h", in_d = "in %d days", tomorrow = "tomorrow",
  due = "%s: %d due (%d new) of %d", nothing = "No decks yet. Say “study the cards in” and a folder.", noview = "I can't show the cards: %s",
}
M.pt = {
  title = "Estudar", front = "O que significa?", flip = "Virar", knew = "Eu sabia", missed = "Errei",
  stop = "Parar de estudar", again = "Continuar", hint = "Diga “virar”, “eu sabia”, “errei” ou “parar de estudar”",
  keys = "espaço: virar   →: sabia   ←: errei", count = "%d de %d", summary = "Resumo", s_knew = "Sabia de primeira",
  s_missed = "Errados", s_done = "Cartões feitos", practise = "Pratique estes", none_due = "Nada para revisar em %s. %s",
  next_due = "O próximo cartão volta %s.", empty = "%s não tem cartões. Escreva um por linha: frente = verso.",
  problems = "%d linhas puladas: %s", left = "Ainda há %d para revisar.", result = "%d de %d feitos, %d errados.",
  closed = "Parei. Seu progresso está salvo.", nodeck = "Não encontrei %s.", which = "Qual baralho? Diga “estudar os cartões em” e uma pasta.",
  denied = "Não posso ler essa pasta sem a sua permissão.", in_min = "em %d min", in_h = "em %d h", in_d = "em %d dias", tomorrow = "amanhã",
  due = "%s: %d para revisar (%d novos) de %d", nothing = "Nenhum baralho ainda. Diga “estudar os cartões em” e uma pasta.", noview = "Não consigo mostrar os cartões: %s",
}
return M
