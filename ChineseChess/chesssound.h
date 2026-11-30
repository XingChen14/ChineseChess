#ifndef CHESSSOUND_H
#define CHESSSOUND_H

#include <QObject>
#include <QSoundEffect>
#include <QUrl>

class ChessSound : public QObject
{
    Q_OBJECT
public:
    explicit ChessSound(QObject *parent = nullptr);
    ~ChessSound();
    /*
    QSoundEffect *m_win =new QSoundEffect(":/sound/WinSound.wav",this);
    QSoundEffect *m_select =new QSoundEffect(":/sound/selectChess.wav",this);
    QSoundEffect *m_move =new QSoundEffect(":/sound/moveChess.wav",this);
    QSoundEffect *m_eat =new QSoundEffect(":/sound/eatChess.wav",this);
    QSoundEffect *m_back =new QSoundEffect(":/sound/backChess.wav",this);
    QSoundEffect *m_general =new QSoundEffect(":/sound/generalSound.wav",this);
    */
    QSoundEffect* m_win = new QSoundEffect(this);
    QSoundEffect* m_select = new QSoundEffect(this);
    QSoundEffect* m_move = new QSoundEffect(this);
    QSoundEffect* m_eat = new QSoundEffect(this);
    QSoundEffect* m_back = new QSoundEffect(this);
    QSoundEffect* m_general = new QSoundEffect(this);

    void voiceWin();    //胜利音效
    void voiceSelect(); //选棋音效
    void voiceMove();   //移动音效
    void voiceEat();    //吃子音效
    void voiceBack();   //悔棋音效
    void voiceGeneral();//将军音效

signals:

};

#endif // CHESSSOUND_H
