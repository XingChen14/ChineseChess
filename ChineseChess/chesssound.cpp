#include "chesssound.h"

ChessSound::ChessSound(QObject *parent) : QObject(parent)
{
    m_win->setSource(QUrl("qrc:/sound/WinSound.wav"));
    m_select->setSource(QUrl("qrc:/sound/selectChess.wav"));
    m_move->setSource(QUrl("qrc:/sound/moveChess.wav"));
    m_eat->setSource(QUrl("qrc:/sound/eatChess.wav"));
    m_back->setSource(QUrl("qrc:/sound/backChess.wav"));
    m_general->setSource(QUrl("qrc:/sound/generalSound.wav"));
}

ChessSound::~ChessSound(){

}

void ChessSound:: voiceWin()
{
    if(m_win!= nullptr)
        this->m_win->play();
}

void ChessSound::voiceSelect()
{
    if(m_select!= nullptr)
        this->m_select->play();
}

void ChessSound:: voiceMove()
{
    if(m_move!= nullptr)
        this->m_move->play();
}

void ChessSound:: voiceEat()
{
    if(m_eat!= nullptr)
        this->m_eat->play();
}

void ChessSound:: voiceBack()
{
    if(m_back!= nullptr)
        this->m_back->play();
}

void ChessSound:: voiceGeneral()
{
    if(m_general!= nullptr)
        this->m_general->play();
}
