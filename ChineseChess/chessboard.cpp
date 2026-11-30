#include "chessboard.h"
#include "ui_chessboard.h"
#include "chesslogic.h"

ChessBoard::ChessBoard(QWidget *parent) :
    QMainWindow(parent),
    ui(new Ui::ChessBoard)
{

    init();

    m_timer = new QTimer;
    m_timeRecord = new QTime(0, 0, 0);
    m_isStart = false;
    connect(m_timer, &QTimer::timeout, this, &ChessBoard::updateTime);

    this->setWindowIcon(QIcon(":/images/chess.svg"));
    ui->setupUi(this);
}

ChessBoard::~ChessBoard()
{
    delete ui;
}


void ChessBoard::init()
{
    // Arreglo compatible con ensamblador
    PieceData pieces[32];

    // Inicializar las piezas en ASM
    asmInit(pieces);

    // Transferir los resultados a Qt
    importPieces(pieces);

    // Conservar configuracion original
    m_chessSteps.clear();
    m_selectID = -1;
    m_checkedID = -1;
    m_isTcpServer = true;
    m_isRed = true;
    m_isOver = false;
    m_isShowStep = false;
}


void ChessBoard::exportPieces(PieceData* pieces)
{
    for (int i = 0; i < 32; i++)
    {
        pieces[i].row = m_chessPieces[i].m_row;
        pieces[i].col = m_chessPieces[i].m_col;
        pieces[i].id = i;

        pieces[i].dead = m_chessPieces[i].m_isDead;
        pieces[i].red = m_chessPieces[i].m_isRed;

        pieces[i].type =
            static_cast<int>(m_chessPieces[i].m_emType);
    }
}

void ChessBoard::importPieces(const PieceData* pieces)
{
    for (int i = 0; i < 32; i++)
    {
        m_chessPieces[i].m_row = pieces[i].row;
        m_chessPieces[i].m_col = pieces[i].col;
        m_chessPieces[i].m_ID = pieces[i].id;
        m_chessPieces[i].m_isDead = pieces[i].dead != 0;
        m_chessPieces[i].m_isRed = pieces[i].red != 0;
        m_chessPieces[i].m_emType =
            static_cast<ChessPieces::m_emTYPE>(
                pieces[i].type);
    }
}


void ChessBoard::reset()
{
    m_Chessvoice.voiceWin();
    m_isOver = true;
    if(m_isStart){
        m_timer->stop();
        m_isStart = false;
    }

}

bool ChessBoard::isRed(int id)
{
    return m_chessPieces[id].m_isRed;
}

bool ChessBoard::isDead(int id)
{
    return m_chessPieces[id].m_isDead;
}

void ChessBoard::killStone(int id)
{
    PieceData pieces[32];

    exportPieces(pieces);

    asmKillStone(pieces, id);

    importPieces(pieces);
}

void ChessBoard::reviveStone(int id)
{
    PieceData pieces[32];

    exportPieces(pieces);

    asmReviveStone(pieces, id);

    importPieces(pieces);
}

void ChessBoard::moveStone(int moveid, int row, int col)
{
    PieceData pieces[32];

    exportPieces(pieces);

    asmMoveStone(pieces, moveid, row, col);

    importPieces(pieces);

    m_isRed = asmChangeTurn(m_isRed) != 0;
}

bool ChessBoard::sameColor(int moveId, int killId)
{
    PieceData pieces[32];

    exportPieces(pieces);

    return asmSameColor(pieces, moveId, killId) != 0;
}

int ChessBoard::getStoneId(int row, int col)
{
    PieceData pieces[32];

    exportPieces(pieces);

    return asmGetStoneId(pieces, row, col);
}

int ChessBoard::getStoneCountAtLine(int row1, int col1, int row2, int col2)
{
    PieceData pieces[32];

    exportPieces(pieces);

    return asmGetStoneCountAtLine(
        pieces,
        row1, col1,
        row2, col2);
}

void ChessBoard::whoWin()
{
    if(m_chessPieces[4].m_isDead && !m_chessPieces[20].m_isDead)
    {
        reset();
        winMessageBox("提示", "本局结束，红方胜利.");
    }

    if(!m_chessPieces[4].m_isDead && m_chessPieces[20].m_isDead)
    {
        reset();
        winMessageBox("提示", "本局结束，黑方胜利.");
    }
}

bool ChessBoard::isChecked(QPoint pt, int &row, int &col)
{
    for(row = 0; row <= 9; row++)
    {
        for(col = 0; col <= 8; col++)
        {
            QPoint temp = center(row, col);
            int x = temp.x()-pt.x();
            int y = temp.y()-pt.y();

            if(x*x+y*y < m_radius*m_radius)
                return true;
        }
    }

    return false;
}

int ChessBoard::relation(int row1, int col1, int row2, int col2)
{
    // 两个坐标：原坐标(row1,col1)，目标坐标(row2,col2)的关系
    // 使用原坐标与目标坐标的行相减的绝对值乘以10 加上原坐标与目标坐标的列相减的绝对值
    // 作为关系值
    // 关系值用于判断是否符合棋子移动规则
    return asmRelation(row1, col1, row2, col2);
}

QPoint ChessBoard::getRealPoint(QPoint pt)
{
    int side = qMin(int((ui->centralwidget->width() - ui->rightWidget->width() / 0.9)), ui->label->height());
    QPoint ret;

    ret.setX(pt.x() / double(side) * 960.0);
    ret.setY(pt.y() / double(side) * 960.0);

    return ret;
}

bool ChessBoard::isGeneral()
{
    int generalId = 20;
    if(!m_isRed)
        generalId=4;

    int row = m_chessPieces[generalId].m_row;
    int col = m_chessPieces[generalId].m_col;

    for (int i=0; i<32; i++) {
        if(i>=16 && m_isRed)
            break;
        if(canMove(i, generalId, row, col) && !m_chessPieces[i].m_isDead)
            return true;
    }
    return false;
}

bool ChessBoard::hongMenFeast()
{
    if(m_chessPieces[4].m_isDead || m_chessPieces[20].m_isDead)
        return false;

    int colBlack = m_chessPieces[4].m_col;
    int colRed = m_chessPieces[20].m_col;
    int rowBlack = m_chessPieces[4].m_row;
    int rowRed = m_chessPieces[20].m_row;

    bool isColEmpty = true;
    if (colBlack == colRed){
        for (int row = rowBlack + 1; row < rowRed ; ++row) {
            if (havePieces(row, colBlack))
                isColEmpty = false;  // 将之间有棋子；非此列为空
        }
    } else {
        isColEmpty = false;
    }

    return isColEmpty;
}

bool ChessBoard::havePieces(int row, int col)
{
    for (auto pieces : m_chessPieces) {
        if (pieces.m_isDead)
            continue;

        if (pieces.m_row == row && pieces.m_col == col)
            return true;
    }

    return false;
}

void ChessBoard::winMessageBox(QString title, QString msg)
{
    QMessageBox message(QMessageBox::Information, title, msg);
    message.setWindowIcon(QIcon(":/images/winwin.png"));
    message.setIconPixmap(QPixmap(":/images/win.jpg"));
    message.setFont(QFont("FangSong", 16, QFont::Bold));
    message.exec();
}

QPoint ChessBoard::center(int row, int col)
{
    QPoint rePoint;
    rePoint.ry() = row*m_distance+m_offset;
    rePoint.rx() = col*m_distance+m_offset;

    return rePoint;
}

QPoint ChessBoard::center(int id)
{
    return center(m_chessPieces[id].m_row, m_chessPieces[id].m_col);
}

void ChessBoard::paintEvent(QPaintEvent *)
{
    QPainter painter(this);
    painter.setRenderHint(QPainter::Antialiasing, true);//渲染提示
    int side = qMin(int(ui->centralwidget->width() - ui->rightWidget->width()), ui->label->height());
    painter.scale(side / 960.0, side / 960.0);
    m_offset = 60;              //距离界面的边距
    m_distance = 90;            //间距为90px
    m_radius = m_distance/2;    //棋子半径为d/2

    for(int i = 0; i <10; i++){
        painter.drawLine(QPoint(m_offset, m_offset+i*m_distance), QPoint(m_offset+8*m_distance, m_offset+i*m_distance));
    }
    for(int i=0; i<9; i++){
        if(i==0 || i==8){
            painter.drawLine(QPoint(m_offset+i*m_distance, m_offset), QPoint(m_offset+i*m_distance, m_offset+9*m_distance));
        }else{
            painter.drawLine(QPoint(m_offset+i*m_distance, m_offset), QPoint(m_offset+i*m_distance, m_offset+4*m_distance));
            painter.drawLine(QPoint(m_offset+i*m_distance, m_offset+5*m_distance), QPoint(m_offset+i*m_distance, m_offset+9*m_distance));
        }
    }

    painter.drawLine(QPoint(m_offset+3*m_distance, m_offset), QPoint(m_offset+5*m_distance, m_offset+2*m_distance));
    painter.drawLine(QPoint(m_offset+3*m_distance, m_offset+2*m_distance), QPoint(m_offset+5*m_distance, m_offset));
    painter.drawLine(QPoint(m_offset+3*m_distance, m_offset+7*m_distance), QPoint(m_offset+5*m_distance, m_offset+9*m_distance));
    painter.drawLine(QPoint(m_offset+3*m_distance, m_offset+9*m_distance), QPoint(m_offset+5*m_distance, m_offset+7*m_distance));

    QRect rect1(m_offset+m_distance,   m_offset+4*m_distance, m_distance, m_distance);
    QRect rect2(m_offset+2*m_distance, m_offset+4*m_distance, m_distance, m_distance);
    QRect rect3(m_offset+5*m_distance, m_offset+4*m_distance, m_distance, m_distance);
    QRect rect4(m_offset+6*m_distance, m_offset+4*m_distance, m_distance, m_distance);
    painter.setFont(QFont("FangSong", m_radius * 5 / 6, 800));
    painter.drawText(rect1, "楚", QTextOption(Qt::AlignCenter));
    painter.drawText(rect2, "河", QTextOption(Qt::AlignCenter));
    painter.drawText(rect3, "汉", QTextOption(Qt::AlignCenter));
    painter.drawText(rect4, "界", QTextOption(Qt::AlignCenter));

    //*******************绘画棋子*******************
    //绘制上次移动棋子的起止位置
    if(m_isShowStep)
        drawLastStep(painter,m_chessSteps);

    for(int i = 0; i < 32; i++)
        drawChessPieces(painter, i);

    //绘制文本棋谱
    drawTextStep();
}

void ChessBoard::drawChessPieces(QPainter &painter, int id)
{
    if(m_chessPieces[id].m_isDead)
        return ;
    QPoint temp = center(id);
    QRect rect(temp.x()-m_radius, temp.y()-m_radius, m_distance, m_distance);
    if(m_selectID == id){
        painter.setBrush(QBrush(QColor(64, 64, 196, 80)));
    }else {
        painter.setBrush(QBrush(QColor(64, 64, 196, 10)));
    }

    painter.setPen(QColor(0, 0, 0));
    painter.drawEllipse(center(id), m_radius, m_radius);
    painter.setFont(QFont("FangSong", m_radius*5/6, 2700));

    if(id<16){
        painter.setPen(QColor(0, 0, 0));
    }else{
        painter.setPen(QColor(255, 0, 0));
    }
    painter.drawText(rect, m_chessPieces[id].getName(m_chessPieces[id].m_isRed), QTextOption(Qt::AlignCenter));
}

void ChessBoard::drawLastStep(QPainter &painter, QVector<ChessStep *> &steps)
{
    int temp = this->m_chessSteps.size();
    if(temp == 0)
        return ;
    QPoint stepFrom = center(steps.last()->m_rowFrom, steps.last()->m_colFrom);
    QRect rectFrom(stepFrom.x()-m_radius, stepFrom.y()-m_radius, m_distance, m_distance);
    painter.setBrush(QColor(0, 0, 0, 0.3*255));
    QPen pen(Qt::SolidLine);
    painter.setPen(pen);
    painter.drawRect(rectFrom);

    QPoint stepTo = center(steps.last()->m_rowTo, steps.last()->m_colTo);
    QRect rectTo(stepTo.x()-m_radius, stepTo.y()-m_radius, m_distance, m_distance);
    painter.setBrush(QColor(0, 0, 0, 0.2*255));
    pen.setStyle(Qt::SolidLine);
    pen.setColor(Qt::black);
    painter.setPen(pen);
    painter.drawRect(rectTo);
}

void ChessBoard::drawTextStep()
{
    ui->labelStepRecord->setText(textStepsRecord);
}

bool ChessBoard::canMove(int moveId, int killId, int row, int col)
{
    if(sameColor(killId, moveId)){
        m_selectID=killId;
        update();
        return false;
    }

    switch (m_chessPieces[moveId].m_emType)
    {
    case ChessPieces::JIANG:
        return canMoveJIANG(moveId, killId, row, col);

    case ChessPieces::SHI:
        return canMoveSHI(moveId, killId, row, col);

    case ChessPieces::XIANG:
        return canMoveXIANG(moveId, killId, row, col);

    case ChessPieces::MA:
        return canMoveMA(moveId, killId, row, col);

    case ChessPieces::CHE:
        return canMoveCHE(moveId, killId, row, col);

    case ChessPieces::PAO:
        return canMovePAO(moveId, killId, row, col);

    case ChessPieces::BING:
        return canMoveBING(moveId, killId, row, col);

    default: break;
    }

    return true;
}

bool ChessBoard::canMoveJIANG(int moveId, int killId, int row, int col)
{
    if (killId != -1 && m_chessPieces[killId].m_emType == m_chessPieces->JIANG)
        return canMoveCHE(moveId, killId, row, col);

    if(isRed(moveId)){
        if(row < 7 || col < 3 || col > 5) return false;
    }else{
        if(row > 2 || col < 3 || col > 5) return false;
    }
    int d=relation(m_chessPieces[moveId].m_row, m_chessPieces[moveId].m_col, row, col);
    if(d==1 || d==10){
        return true;
    }
    return false;
}

bool ChessBoard::canMoveSHI(int moveId, int killId, int row, int col)
{
    Q_UNUSED(killId);
    if(isRed(moveId)){
        if(row < 7 || col < 3 || col > 5) return false;
    }else{
        if(row > 2 || col < 3 || col > 5) return false;
    }

    int d=relation(m_chessPieces[moveId].m_row, m_chessPieces[moveId].m_col, row, col);
    if(d == 11)
        return true;

    return false;
}

bool ChessBoard::canMoveXIANG(int moveId, int killId, int row, int col)
{
    Q_UNUSED(killId);
    int d=relation(m_chessPieces[moveId].m_row, m_chessPieces[moveId].m_col, row, col);
    if(d!= 22)
        return false;

    int row_eye= (m_chessPieces[moveId].m_row + row)/ 2;
    int col_eye= (m_chessPieces[moveId].m_col + col)/ 2;

    if(getStoneId(row_eye,col_eye)!= -1)
        return false;

    if(isRed(moveId)){
        if(row< 4)
            return false;
    }else{
        if(row> 5)
            return false;
    }

    return true;
}

bool ChessBoard::canMoveMA(int moveId, int killId, int row, int col)
{
    Q_UNUSED(killId);
    int d=relation(m_chessPieces[moveId].m_row, m_chessPieces[moveId].m_col, row, col);
    if(d!=12 && d!=21)
        return false;

    if(d==12){
        if(getStoneId(m_chessPieces[moveId].m_row, (m_chessPieces[moveId].m_col+ col) /2) != -1)
            return false;
    }else{
        if(getStoneId((m_chessPieces[moveId].m_row+ row) /2 ,m_chessPieces[moveId].m_col) != -1)
            return false;
    }

    return true;
}

bool ChessBoard::canMoveCHE(int moveId, int killId, int row, int col)
{
    Q_UNUSED(killId);
    int ret = getStoneCountAtLine(m_chessPieces[moveId].m_row, m_chessPieces[moveId].m_col, row, col);
    if(ret == 0)
        return true;

    return false;
}

bool ChessBoard::canMovePAO(int moveId, int killId, int row, int col)
{
    int ret = getStoneCountAtLine(row, col, m_chessPieces[moveId].m_row, m_chessPieces[moveId].m_col);
    if(killId != -1){
        if(ret == 1)
            return true;
    }else{
        if(ret == 0)
            return true;
    }
    return false;
}

bool ChessBoard::canMoveBING(int moveId, int killId, int row, int col)
{
    Q_UNUSED(killId);
    int d=relation(m_chessPieces[moveId].m_row, m_chessPieces[moveId].m_col, row, col);
    if(d!= 1 && d!= 10)
        return false;

    if(isRed(moveId)){
        if(row> m_chessPieces[moveId].m_row)
            return false;

        if(m_chessPieces[moveId].m_row>= 5 && m_chessPieces[moveId].m_row== row)
            return false;
    }else{
        if(row< m_chessPieces[moveId].m_row)
            return false;
        if(m_chessPieces[moveId].m_row<= 4 && m_chessPieces[moveId].m_row== row)
            return false;
    }

    return true;
}

bool ChessBoard::canSelect(int id)
{
    PieceData pieces[32];

    exportPieces(pieces);

    return asmCanSelect(pieces, id, m_isRed) != 0;
}

void ChessBoard::mouseReleaseEvent(QMouseEvent *ev)
{
    if (ev->button() != Qt::LeftButton || m_isOver== true) {
        return;
    }
    QPoint pt= ev->pos();
    pt=getRealPoint(pt);
    click(pt);
}

void ChessBoard::click(QPoint pt)
{
    int row, col;
    bool isClicked = isChecked(pt, row, col);
    if (!isClicked) {
        return;
    }

    int id = getStoneId(row, col);
    clickPieces(id, row, col);
}

void ChessBoard::clickPieces(int id, int row, int col)
{
    if (this->m_selectID == -1) {   //点击而不拖动
        trySelectStone(id);
    } else {                        //点击后拖动，是点击两下还是拖动？
        tryMoveStone(id, row, col);
    }
}

void ChessBoard::trySelectStone(int id)
{
    if (id == -1) {
        return;
    }

    if (!canSelect(id)) {
        return;
    }

    m_selectID = id;
    update();
    m_Chessvoice.voiceSelect();
}

void ChessBoard::tryMoveStone(int killid, int row, int col)
{
    if (killid != -1 && sameColor(killid, m_selectID)) {    //同阵营，相当于点击另外一个棋子
        trySelectStone(killid);
        return;
    }

    bool ret = canMove(m_selectID, killid, row, col);
    if (ret) {
        doMoveStone(m_selectID, killid, row, col);
        m_selectID = -1;
        update();
    }
}

void ChessBoard::doMoveStone(int moveid, int killid, int row, int col)
{
    saveStep(moveid, killid, row, col, m_chessSteps);

    killStone(killid);
    moveStone(moveid, row, col);
    whoWin();

    if(killid== -1)
        m_Chessvoice.voiceMove();
    else
        m_Chessvoice.voiceEat();

    if(isGeneral())
        m_Chessvoice.voiceGeneral();
}

void ChessBoard::saveStep(int moveid, int killid, int row, int col, QVector<ChessStep *> &steps)
{
    ChessStep* step = new ChessStep;
    step->m_colFrom = m_chessPieces[moveid].m_col;
    step->m_colTo = col;
    step->m_rowFrom = m_chessPieces[moveid].m_row;
    step->m_rowTo = row;
    step->m_moveID = moveid;
    step->m_killID = killid;

    steps.append(step);
    textStepsRecord = textStep(moveid, row, col);
}

QString ChessBoard::textStep(int id, int row, int col)
{
    int rowFrom= m_chessPieces[id].m_row;
    int rowTo= row;
    int colFrom= m_chessPieces[id].m_col;
    int colTo= col;

    QString temp="";
    QString name=m_chessPieces[id].getName(m_chessPieces[id].m_isRed);
    QString textCol= m_chessPieces[id].getColText(colFrom);
    QString textRow= m_chessPieces[id].getRowText(rowTo);
    temp.append(name).append(textCol).append(textRow);

    //兵炮车将
    if(m_chessPieces[id].m_emType==6 || m_chessPieces[id].m_emType==5 || m_chessPieces[id].m_emType==4 || m_chessPieces[id].m_emType==0)
    {
        //行相等
        if(rowFrom== rowTo)
        {
            temp.append(m_chessPieces[id].getColText(colTo));
            return temp;
        }
        //移动的格数
        temp.append(m_chessPieces[id].getMoveText(rowFrom, rowTo));
    }
    else    //马相士
    {
        //移动后所在列
        temp.append(m_chessPieces[id].getColText(colTo));
    }
    return temp;
}

// back为什么要使用三个函数来实现？？？？？
void ChessBoard::backOne()
{
    if(this->m_chessSteps.size() == 0 || m_isOver)
        return;
    ChessStep *step = this->m_chessSteps.last();
    m_chessSteps.removeLast();
    back(step);
    update();
    delete step;
    m_Chessvoice.voiceBack();
}

void ChessBoard::back(ChessStep *step)
{
    reviveStone(step->m_killID);
    moveStone(step->m_moveID, step->m_rowFrom, step->m_colFrom);
}

void ChessBoard::back()
{
    backOne();
}

void ChessBoard::updateTime()
{
    *m_timeRecord = m_timeRecord->addSecs(1);
    ui->lcdNumber->display(m_timeRecord->toString("hh:mm:ss"));

    if(m_isStart == false){
        ui->ptnStart->setText("开始");
    }else{
        ui->ptnStart->setText("暂停");
    }
}


void ChessBoard::on_ptnStart_clicked()
{
    if(!m_isStart) {
        m_timer->start(1000);
        ui->ptnStart->setText("暂停");
    }
    else {
        m_timer->stop();
        ui->ptnStart->setText("继续");
    }
    m_isStart = !m_isStart;
}

void ChessBoard::on_ptnRefresh_clicked()
{
    m_timer->stop();
    m_timeRecord->setHMS(0, 0, 0);
    ui->lcdNumber->display(m_timeRecord->toString("hh:mm:ss"));
    m_isStart=false;
    ui->ptnStart->setText("开始");
    ui->ptnStart->setEnabled(true);
}

void ChessBoard::on_ptnRestart_clicked()
{
    init();
    on_ptnRefresh_clicked();
    update();
}

void ChessBoard::on_ptnBack_clicked()
{
    back();
    update();
}

void ChessBoard::on_ptnShowSteps_clicked()
{
    m_isShowStep = !m_isShowStep;
    update();
}

void ChessBoard::on_ptnToMenu_clicked()
{
    emit this->toMenu();
}
